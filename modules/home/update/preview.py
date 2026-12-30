"""Review a dix 3 JSON report. Only explicit confirmation returns success."""

import curses
import json
import sys
from difflib import SequenceMatcher
from pathlib import Path
from unicodedata import east_asian_width

RED, GREEN, YELLOW, BLUE, TEAL, FAINT, OLD = 1, 2, 3, 4, 6, 8, 15
GROUPS = {
    "system": ("System", TEAL),
    "Removed": ("Removed", RED),
    "Downgraded": ("Downgraded", RED),
    "Mixed": ("Mixed", YELLOW),
    "Added": ("Added", GREEN),
    "Upgraded": ("Upgraded", GREEN),
    "Changed": ("Changed", YELLOW),
}


def size(n):
    for unit in ("B", "KiB", "MiB", "GiB"):
        if abs(n) < 1024 or unit == "GiB":
            return f"{n:+.0f} B" if unit == "B" else f"{n:+.2f} {unit}"
        n /= 1024


def version(v):
    name = v["name"] or "unversioned"
    return name if v["amount"] == 1 else f"{name} ×{v['amount']}"


def versions(row):
    main, extra = [], []
    for v in row["versions"]:
        kind = v["kind"]
        if kind == "changed":
            main.append((version(v["old"]), version(v["new"])))
        elif kind == "amount_changed":
            name = v["version"]["name"] or "unversioned"
            main.append((f"{name} ×{v['old_amount']}", f"{name} ×{v['new_amount']}"))
        elif kind in ("added", "removed"):
            name = version(v["version"])
            main.append(("—", name) if kind == "added" else (name, "—"))
        else:
            raise ValueError(f"Unknown version change {kind}")

    # Fold only if both sides of the same change have a matching base version.
    for old, new in main.copy():
        for suffix in ("-fish-completions", "-lib"):
            pair = (old + suffix, new + suffix)
            if pair in main:
                main.remove(pair)
                extra.append(pair)
    return main, extra


def groups(data):
    result = {key: [] for key in GROUPS}
    for row in data["diffs"]:
        key = row["status"]
        if key == "Upgraded" and row["name"].startswith("nixos-system-"):
            key = "system"
        result[key].append((row, *versions(row)))
    return result


def foldable(row):
    return row["status"] == "Changed" and row["kind"] in ("size", "amount")


def cells(text):
    return sum(2 if east_asian_width(ch) in "WF" else 1 for ch in text)


def change(old, new, color):
    yield old, OLD
    yield " → ", FAINT
    for op, _, _, start, end in SequenceMatcher(None, old, new, autojunk=False).get_opcodes():
        yield new[start:end], 0 if op == "equal" else color


def layout(packages, width, opened):
    # Each line carries its own click target and styled text spans.
    lines = []

    def line(key, *spans):
        parts, used = [], 0
        for text, color in spans:
            for ch in text:
                if used + cells(ch) > width:
                    lines.append((key, parts))
                    parts, used = [("    ", 0)], 4
                if parts and parts[-1][1] == color:
                    parts[-1] = (parts[-1][0] + ch, color)
                else:
                    parts.append((ch, color))
                used += cells(ch)
        lines.append((key, parts))

    for group, rows in packages.items():
        if not rows:
            continue
        title, color = GROUPS[group]
        key = group if any(foldable(row) for row, _, _ in rows) else None
        arrow = ("  ▾" if key in opened else "  ▸") if key else ""
        line(key, (f"{title}   {len(rows)}", color), (arrow, BLUE))
        for row, main, extra in rows:
            if group not in opened and foldable(row):
                continue
            key = ("pkg", row["name"]) if extra else None
            marker = ("  ▾ " if key in opened else "  ▸ ") if key else "    "
            delta = row["size_delta"]
            for i, pair in enumerate(main or [None]):
                label = row["name"] if not i else "↳"
                left = [(marker if not i else "    ", BLUE), (label, RED if color == RED else 0)]
                right = size(delta) if delta and not i else ""
                if pair:
                    old, new = pair
                    gap = max(2, min(49, width - 34) - 4 - cells(label) - cells(old))
                    if cells(label) + cells(old + new + right) + gap + 8 > width:
                        line(key, *left)
                        left, gap = [], 6
                    left.extend([(" " * gap, 0), *change(old, new, color)])
                used = sum(cells(text) for text, _ in left)
                if right and used + len(right) >= width:
                    line(key, *left)
                    left, used = [], 0
                if right:
                    left.append((right.rjust(width - used), YELLOW if delta > 0 else TEAL))
                line(key, *left)
            if key in opened:
                for old, new in extra:
                    line(key, ("      ↳ ", BLUE), *change(old, new, color))
            if row["has_omitted_versions"]:
                line(None, ("      … additional versions omitted", YELLOW))
        line(None)
    if lines and not lines[-1][1]:
        lines.pop()
    return lines or [(None, [("No package changes", TEAL)])]


def review(screen, data):
    curses.curs_set(0)
    curses.use_default_colors()
    for color in (RED, GREEN, YELLOW, BLUE, TEAL, FAINT, OLD):
        curses.init_pair(color, color if color < curses.COLORS else 7, -1)
    curses.mousemask(curses.BUTTON1_PRESSED | curses.BUTTON4_PRESSED | curses.BUTTON5_PRESSED)
    curses.mouseinterval(0)
    packages = groups(data)
    paths = data["paths"]
    delta = data["size_new"] - data["size_old"]
    total = size(delta)
    summary = f"Paths  {paths['old']} → {paths['new']}   (+{paths['added']}  −{paths['removed']})"
    folds = {("pkg", row["name"]) for rows in packages.values() for row, _, extra in rows if extra}
    if any(foldable(row) for row, _, _ in packages["Changed"]):
        folds.add("Changed")
    manual = None
    previous = None
    selected = None
    top = 0
    while True:
        screen.erase()
        height, columns = screen.getmaxyx()
        if height < 10 or columns < 40:
            screen.addnstr(0, 0, "Resize to 40x10 or Q to cancel", max(0, columns - 1))
            if screen.getch() in (27, ord("q"), ord("Q")):
                return False
            continue
        width, count = min(90, columns - 4), height - 7
        # Measure wrapped lines, then respect manual choices even after a resize.
        if previous != (width, count, manual):
            opened = folds if manual is None else manual
            lines = layout(packages, width, opened)
            if manual is None and folds and len(lines) > count:
                opened = set()
                lines = layout(packages, width, opened)
            targets = {}
            for index, (key, _) in enumerate(lines):
                if key:
                    targets.setdefault(key, index)
            previous = width, count, manual
        top = min(max(0, top), max(0, len(lines) - count))
        screen.addstr(0, 2, "NixOS   /   System changes", curses.color_pair(BLUE) | curses.A_BOLD)
        screen.addstr(1, 2, summary if width >= 64 else summary.split("   (")[0])
        screen.addstr(1, width - len(total) + 2, total, curses.color_pair(YELLOW if delta > 0 else TEAL))
        for y, (key, spans) in enumerate(lines[top:top + count], 3):
            screen.move(y, 2)
            if key and key == selected:
                screen.addstr(y, 0, "┃ ", curses.color_pair(BLUE))
            for text, color in spans:
                screen.addstr(text, curses.color_pair(color))
        help_line = "j/k Move    h/l Collapse/expand    Enter/Click Toggle    A All    PgUp/PgDn Scroll"
        if width < cells(help_line):
            help_line = "j/k Move   h/l Fold/unfold   A All"
        screen.addstr(height - 3, 2, help_line if targets else "↑↓ Scroll    PgUp/PgDn Page", curses.color_pair(OLD))
        screen.addstr(height - 2, 2, "Y  Switch    N / Q  Cancel", curses.A_BOLD)
        k = screen.getch()
        if k in (ord("y"), ord("Y")):
            return True
        if k in (27, ord("n"), ord("N"), ord("q"), ord("Q")):
            return False
        if k == curses.KEY_MOUSE:
            selected = None
            try:
                _, x, y, _, button = curses.getmouse()
            except curses.error:
                continue
            if button & curses.BUTTON4_PRESSED:
                top -= 3
            elif button & curses.BUTTON5_PRESSED:
                top += 3
            elif button & curses.BUTTON1_PRESSED and 3 <= y < 3 + count and top + y - 3 < len(lines):
                selected = lines[top + y - 3][0]
                if selected is None:
                    continue
                k = 32
        if k in (curses.KEY_DOWN, ord("j"), 9, curses.KEY_UP, ord("k"), curses.KEY_BTAB):
            down = k in (curses.KEY_DOWN, ord("j"), 9)
            step = 1 if down else -1
            start = targets.get(selected, -1)
            if not top <= start < top + count:
                start = top - 1 if down else top + count
            # Scroll through long stretches without jumping over unseen changes.
            for key in list(targets)[::step]:
                pos = targets[key]
                if (pos - start) * step > 0 and top - 1 <= pos <= top + count:
                    selected = key
                    top = min(pos, max(top, pos - count + 1))
                    break
            else:
                top += step
        elif k in (10, 13, curses.KEY_ENTER, 32, ord("h"), ord("l"), curses.KEY_LEFT, curses.KEY_RIGHT):
            visible = [key for key, pos in targets.items() if top <= pos < top + count]
            if not visible:
                continue
            if selected not in visible:
                selected = visible[0]
            if k in (ord("l"), curses.KEY_RIGHT):
                manual = opened | {selected}
            elif k in (ord("h"), curses.KEY_LEFT):
                manual = opened - {selected}
            else:
                manual = opened ^ {selected}
            if selected in manual:
                pos = targets[selected]
                top = min(pos, max(top, pos - count + 4))
        elif k in (ord("a"), ord("A")):
            manual = set() if opened == folds else folds
        elif k in (curses.KEY_NPAGE, curses.KEY_PPAGE):
            top += count if k == curses.KEY_NPAGE else -count
            selected = None


if __name__ == "__main__":
    report = json.loads(Path(sys.argv[1]).read_text())
    try:
        approved = curses.wrapper(review, report)
    except KeyboardInterrupt:
        approved = False
    sys.exit(0 if approved else 10)
