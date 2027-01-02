# NixOS 迁移进度

更新于 2027-01-02。阶段 22 已完成。神舟 hasee 从第 2 代启动，已切换至第 4 代。保留 Arch 双系统和原引导顺序。

## 下次从这里开始

**下次核对 Polkit 激活状态，再查虎整自定义词。** 见阶段 23。无需为验证专门重启，之后回到安装联网。

- 下次自然重启后验证 QS 首次解锁、`session-unlocked.target` 和 Codex 免登录。无需为此专门重启。
- 神舟 NixOS 是日常主力，`~/Projects/nixos` 是主仓库。Arch 留作后备，停止日常维护。学习 VM 保留，停止主动同步。HomeMaid Remote 暂留，神舟稳定后再核对临时副本并清理。
- 本地核对时 NixOS main 为 `e2b9d39`，私有 Mihomo master 为 `1d03ad8`，均与本地远端跟踪分支一致。未重新查询远端或同步其他机器。

## 工作方式

- 用户亲自执行 `update` 和 `nix flake update`，包括指定输入更新。先解释命令，等用户完成后再比对和同步锁文件。学习升级流程时也留给用户执行整套系统的预览、构建和回滚。
- 仅按需跨机同步，排除 `.codex-attachments`。同步前核对两端 HEAD 和工作区，已推送提交快进同步，未推送提交可用 Git bundle 快进同步。不要覆盖用户改动。配置改动、同步、构建、激活、提交分别记录。
- 用户喜欢中文、简洁解释原理和取舍、并排比较写法。常规修改由助手直接检查、编辑、构建、切换并验证系统代和运行效果，简述关键命令。重要改动先讨论，等用户确认后再切换。系统升级仍由用户亲自操作。
- 仅在学习虚拟机上通过 SSH 执行 `sudo -n /run/current-system/sw/bin/nixos-rebuild switch --flake /home/bingo/Projects/nixos#nixos-vm`。切换前核对副本，避免激活无关改动。[VM 配置](hosts/nixos-vm/default.nix) 仅给 bingo 的这条命令免密。用户可写 flake，实际等同于授予虚拟机 root 权限，真机不沿用。
- 登录和虚拟机 Neovim 的 Git 拉取也由用户操作。图形问题可直接查看虚拟机窗口截图。用户已授权需要时直接重启这台虚拟机，无需再次询问。优先正常重启，仍由用户登录。
- 仅安装的包放 home.packages，按字母排序，不分组。简单配置留在 home.nix，涉及多处配置的同一功能拆成一个模块，带脚本、模板的用目录和 default.nix。快捷键里 PATH 已有的程序直接写命令名，仅作为依赖的工具用 lib.getExe 或 lib.getExe'。适度嵌套，单项用点号，组内按字母排序。Alejandra 格式化。按功能分开提交，使用 Conventional Commits。独立仓库各自处理，提交和推送分开。
- 查虚拟机用 `virsh -c qemu:///system list --all` 和 `virsh -c qemu:///system net-dhcp-leases default`。域名为 `nixos`，主机名为 `nixos-vm`，用户为 `bingo`。优先复用 Kitty SSH 分屏或现有连接参数。本次通过 SSH Agent 和已有 known_hosts 直连，IP 和临时文件可能变化。不要在文档写密钥、令牌或密码。

## 阶段索引

### 01 · 基础系统

[flake.nix](flake.nix) 锁定 nixos-unstable，HM 跟随同一 nixpkgs，作为 NixOS 模块集成。禁用 channel。系统和 HM 的 stateVersion 均为 26.11，升级时保持不变。[系统配置](configuration.nix) 管会话和系统集成。UEFI、systemd-boot、Btrfs 的 `@`、`@home`、`@nix`、scrub、zram、NetworkManager 和密钥 SSH 已启用。[硬件配置](hosts/nixos-vm/hardware-configuration.nix) 真机重新生成。快照、swapfile、Impermanence 暂缓。

### 02 · 命令行环境

[home.nix](home.nix) 和 [HM 模块](modules/home) 管 Fish、Starship、Atuin、Zoxide、Git、Delta、Lazygit、Yazi 等。登录 Shell 由系统管理。只供编辑器使用的工具放 Neovim extraPackages。项目开发环境按需做。

### 03 · Neovim

独立仓库 `~/.config/nvim`，上次两端 `b8dd65f`。跨平台复用 Lua 和 lazy.nvim。NixOS 禁用 Mason，由 HM 提供依赖，已适配 qmlls 路径。[git-clone.nix](modules/home/git-clone.nix) 仅在目录缺失时克隆，不覆盖、不自动拉取。新机手动执行一次 `:lua require("nvim-treesitter").install("all", { max_jobs = 4 })`，已有 TSUpdate 钩子，VM 验证 319 个解析器。Markdown 预览用 mdkite，`<leader>mp` 切换主题。

### 04 · Niri 和虚拟显示

- NixOS 的 programs.niri 管会话与 Portal，[HM Niri 模块](modules/home/niri/default.nix) 管设置和校验，关闭重复的 systemd 和 portalPackage。Monique、Matugen 写入 `~/.config/niri/generated/`，可选 include 缺失时的警告符合预期。[118 条绑定](modules/home/niri/bindings.nix) 已对照，未逐一实按。已验证热重载、XWayland。通过 SSH 操作 Niri 时从用户 systemd 环境取 NIRI_SOCKET。
- 保留 VirtIO 3D、Intel EGL Headless，关闭 SPICE OpenGL。纯 2D 曾让 Niri 输出为空。Arch 专用入口 `~/.local/share/applications/nixos-vm-console.desktop` 用 `GDK_BACKEND=wayland GDK_GL=disable`，原文件同路径加 `.x11.bak`。原生 Wayland 下菜单和 Cmd+Enter 正常。固定分辨率已移除。已禁用 Niri 电源键处理，未实按复测。

### 05 · 字体与指针

系统提供更纱黑体、Maple Mono NL、Noto CJK 和 Emoji。最终无衬线 Sarasa UI SC，等宽 JetBrainsMonoNL Nerd Font，已验证中英文回退和占格。Niri 直接配置 macOS 28px，使用 apple-cursor，不启用 home.pointerCursor。非自由包按需放行。

### 06 · Kitty

[Kitty](modules/home/kitty/default.nix) 使用 Catppuccin Mocha、13pt，继承系统等宽字体。远程控制仅 socket，地址 `unix:$XDG_RUNTIME_DIR/kitty-{pid}`。验证分屏导航、Stack、回滚历史和 smart-splits。新机缺少 relative_resize.py 时执行 `:Lazy build backend-kitty`。希望无感恢复终端会话，暂缓自制方案。Niri 缺少 GNOME SessionManager，注销恢复未验证。

### 07 · Fcitx5、Rime 和输入法切换

- [Fcitx5](modules/home/fcitx5.nix) 仅用 Rime，按程序共享会话，关闭 clipboard、quickphrase、unicode。由 Niri 的 `app-org.fcitx.Fcitx5@autostart.service` 启动，HM 不重复启动。Ctrl+Space 补全通过。
- [芝士虎](modules/home/rime/) 仅启用 tiger_sentence，当前版本见阶段 18。个人词库和 options 可写。保留纠错、词库、Lua 和统计补丁，详见 [Issue #1](https://github.com/viui798/viui-tiger-sentense/issues/1)。按位置改 key_binder，升级必须复核索引。保留全局选单和方向键，移除 Ctrl+. 冲突。新方案未生效时先查 build 缓存，曾需停 Fcitx5、备份移开 build 后重启，勿动个人词库。退出时自学习数据库备份偶有报错。
- [Kitty watcher](modules/home/kitty/input_method.py) 根据 IS_NVIM 和 NVIM_MODE 异步调用 busctl，同一场景尊重手动切换。实测 Fish、less、Neovim 插入和普通模式，SSH 和 Codex 仅模拟。Arch 旧输入法备份 `~/.local/share/fcitx5/cheese-migration.bQKoTm/original`，临时试打数据曾移到 `~/.cache/rime-migration.mU6Lxe`。xremap 留到真机。

### 08 · 音频、剪贴板和截图

PipeWire、WirePlumber、RTKit、PulseAudio 兼容、pavucontrol 已配置。播放和 playerctl 正常，媒体键未实按。wl-clipboard 和 HM cliphist 文字、图片历史及 Neovim 识别通过。Mark Shot 旧版验证 PNG 截图和选区，长截图、录屏及新版实际截图待验收。打包见阶段 18。

### 09 · Quickshell 与通知

- [QS 模块](modules/home/quickshell/default.nix) 使用独立配置仓库，HM 管服务和依赖。保留 graphical-session.target 关联，已验证自启、通知总线、横幅、pactl、二维码、封面解码及 Alt+V 文本粘贴。图片、文件粘贴和真机亮度恢复待测。默认空闲 10 分钟熄屏、15 分钟锁屏、20 分钟睡眠，VM 已禁挂起。
- 两端锁屏走 login PAM。Arch 在 `/etc/pam.d/login` 加 GNOME Keyring 支持，备份同路径加 `.before-gnome-keyring`。VM 密钥环解锁见阶段 17。QS 曾在重启后因 Qt Wayland 屏幕事件崩溃并由 systemd 恢复，另有一次崩溃原因未定。

### 10 · 浏览器与桌面应用

- Firefox 安装中文语言包，偏好交给 GUI 和 Sync。Chrome 无额外 flags，已验证 Wayland text-input-v3 和虎码。Mod+B 动态启动默认浏览器，Mod+E 启动 Nautilus，均通过。GVfs、udiskie 无托盘、Adwaita 图标和 gst-thumbnailers 已配置。Clapper H.264/AAC、媒体控制和视频缩略图通过。新增缩略图组件后重启 Nautilus。
- [writable-config-file.nix](modules/home/writable-config-file.nix) 解决应用拒绝软链接。模板变更或文件缺失才写普通文件，权限 0600，留一份 .bak，标记在 `$XDG_STATE_HOME/writable-config/`。Mark Shot 用 replace，SPlayer Next 用 JSON 递归 merge，数组整体替换。SPlayer 偏好已验，播放未测。Telegram 可用，QQ 登录后中文输入和托盘未验。Mission Center 可运行，VM 显卡 Vulkan 有误，额外传感器待验。
- [VM 配置](hosts/nixos-vm/default.nix) 禁挂起，保留熄屏与锁屏。VirtIO GPU 恢复曾卡在 dma_fence_default_wait，正常重启也卡住。**SPICE 双向文字剪贴板未解决**。系统代理已启用，用户代理曾报无法连接 X-server，手动连接后双向仍失败。若恢复排障，先查 DISPLAY、XWayland 和代理启动时序，再查 Wayland 剪贴板。
- Seahorse 和 GNOME Keyring 正常。BlueZ、Blueman 已启用，VM 无适配器，真机验收。

### 11 · SSH 与敏感信息

- [rbw](modules/home/rbw.nix) 用两个用户 socket 按需启动，关闭 GCR SSH Agent，保留 GNOME Keyring 和 PAM。沿用 Bitwarden 密钥，无需另跑 ssh-agent install。验证 SSH_AUTH_SOCK、4 把密钥与 GitHub SSH 认证。未开启签名确认。[rbw-pinentry](packages/rbw-pinentry.nix) 仅登录和解锁复用密钥环主密码，重试绕过缓存，条目二次验证交给 Qt。升级 rbw 时复核请求格式。
- [SSH](modules/home/ssh/default.nix) Include config.local，GitHub 443、60 秒保活。两端连接生产别名前必须输入 YES，ssh -G 也会触发，无终端拒绝。仅验证确认分支，未连生产。SUDO_ASKPASS 用 Seahorse，sudo -A 已通过，SSH_ASKPASS 关闭。
- [home.secretFiles](modules/home/secrets/default.nix) 运行时用 rbw 和 Jinja2 渲染，整份替换，失败保留旧文件。明文仅写权限 0600 的用户文件，不进 Git、Store 或进度文档。Arch 宿主机已启用 zstd zram，曾因内存不足杀掉 QEMU 和 qvidcap。重启后临时 SSH 公钥可从 configuration.nix 恢复。

### 12 · 初始化、天气和 Android 工具

Niri 启动锁屏成功退出后运行 [sync-secrets --first-login](modules/home/secrets/default.nix)。缺少任一密钥配置文件时自动打开 Kitty 执行 `sync-secrets`，文件齐全则跳过。已模拟取消、重试和跳过，真实新机弹窗待验。字段更新或初始化失败可手动运行 `sync-secrets`。缺配置时交互设置 Vaultwarden 域名、邮箱和 pinentry，读取异常可能覆盖旧配置。HM 激活时密码库锁定则跳过，不交互。已验证 SSH、天气、WakaTime、Nix 配置权限和 QS 温度，WakaTime 收数未验。android-tools 的 ADB、fastboot 命令正常，USB uaccess 由 systemd 提供。壁纸与配色见阶段 17。

### 13 · Codex

[HM 可写配置](modules/home/codex.nix) 仅声明偏离默认值的固定偏好，模型和推理强度由 /model 保存。VM 独立数据、V2 记忆、设备码登录、Keyring 存储和无 auth.json 已验证。共享 daemon 登录自启，QS 服务有 websocat。用户确认额度和 Kitty Ctrl+. 正常，Sidekick 未单独交互验收。Arch 偶发额度空白的根因未证实。

### 14 · 升级、回滚和 Store 维护

- 第 82 代 `7eeaba6` 更新 nixpkgs 到 `cdaea04`、HM 到 `b6cc56a`，QQ 补 Nettle 3，Mission Center 修 nvtop 路径。演练 dry-build、build、diff-closures、dry-activate、switch 和重启。82 回滚到 81 后再次 switch 复用 82。系统回滚不改 Git，撤销源码升级要一起处理锁和补丁。
- [系统原生 GC](configuration.nix) 每周一零点运行，错过补执行，按 30 天清理。启动菜单限制 10 条，不保证保留 10 代。手动 GC、全量及增量去重通过。真机初装后可手动运行一次 `nix store optimise`。阶段 18 引入 nh 仅用于升级。

### 15 · Mihomo

[mihomo.nix](modules/home/mihomo.nix) 在学习 VM 禁用。启用时 sync-secrets 成功后从 rbw 获取私有 Gist 地址，首次克隆到 `~/.config/mihomo`，已有仓库不覆盖、不自动拉取。可能要确认 SSH 主机身份。mihomo.path 监听 .git/clone-complete，保存 YAML 不触发启动。临时单元验证通过。手动改动或拉取后用 Fish 的 mrt 重启并看日志，会应用未提交内容。Arch 保留原自动部署。真机验收见后续阶段。

### 16 · 迁移范围盘点

用户确认跳过 gh、tokei 和 scrcpy。虚拟化只用于学习，NixOS 不配 QEMU/KVM 宿主、libvirt 或 virt-manager。第二台机器再拆 hosts、主机名和硬件配置。阶段 19～21 见文末。

### 17 · 桌面服务、登录、壁纸与配色

- **登录**。第 100 代起 greetd 首次自动登录 niri-session，Niri 调 QS 锁屏。锁屏建立前用户会话已启动，浏览器和 Telegram 也随会话启动，不固定工作区。已验证重启、PAM 解锁 Keyring、注销回 agreety。自绘 greeter 曾因家目录 ACL mask 重置黑屏，已移除 Cage 和 greeter ACL。恢复旧方案还需对应 QS 和 ACL，见 NixOS `43c03fb`、QS `97e2d44`。
- **图标与 Qt**。GTK 用 MoreWaita 和 AdwaitaLegacy。移除 qt6ct，保留 HM `qt.enable = true`，确保冷启动有 QML2_IMPORT_PATH 和 QT_PLUGIN_PATH，否则 QS 可能找不到 Niri。系统 [HiTahoe](packages/hitahoe-icon-theme.nix) 按 UserOriginal、SystemOriginal、MacTahoe 查找。用户别名由 HM 链接到用户 profile 的 hicolor。只启用系统图标缓存。KDE Polkit、UPower、power-profiles-daemon、有线网络弹窗验证通过。
- **壁纸**。第 106 代 NixOS `c25607f`、QS `d347483`、chezmoi `674e47e`。两端统一 `~/.cache/wallpaper/`，current.jpg、current.id 和 24 张按 Wallhaven ID 命名的 JPEG。旧代回滚注意缓存布局和 QS 版本。[wallpaper.sh](modules/home/wallpaper/wallpaper.sh) 登录由 awww 恢复，缺图补齐，每 30 分钟或 Shuffle 切换最旧候选。flock 和 mv --exchange 保护换图，成功后更新 ID、reload Matugen，OnSuccess 补图。
- **配色**。[colors.sh](modules/home/matugen/colors.sh) 启动检查 QS colors.json，监听 dconf，换图或 reload 生成 Niri 和 QS 配色，缺图用 `#4285f4`。Niri、总览和锁屏共用 surface_container.dark。仅缺 Niri 配色时可执行 `systemctl --user reload matugen.service`。Arch 定时轮换、VM 第 106 代重启恢复和补齐通过。首次无缓存和换图失败回滚做过隔离测试，多屏热插拔待真机验收。

### 18 · 本地升级与 Quickshell 更新组件

**仓库与自定义包**

- 两端均使用 `~/Projects/nixos`。VM 通过 HTTPS 克隆，推送地址为 SSH，已通过首次真实升级验证。旧副本在 `~/.local/state/nixos-before-git.Xv0Eve9z/nixos`。独立的 QS 仓库只在 Arch 提交，再把同一提交同步到 VM。HM 不会自动更新已有仓库。
- [nix-packages](https://github.com/bingo084/nix-packages) 在 Arch 的 `~/Projects/nix-packages`，本地 `58059f2`。NixOS 以非 flake 输入和 overlay 引用，锁定 `e0b4aa0`。每日 21:17 UTC 或手动触发 [四包 CI](https://github.com/bingo084/nix-packages/actions/runs/52566455864)，使用内置令牌避免匿名限流。单包失败会继续检查并最终报错。用户已开启失败通知。无需 NUR 或本地 nvchecker。
- 第 110～112 代完成四包迁移。qml-niri 0.4.0 已验证运行时插件。Mark Shot 0.2.11 继续用 x86_64 AppImage，上游 Rust 构建曾耗尽 4 GiB VM 内存。新版启动和显示器枚举通过，旧版也有 dead_hamza 警告。MacTahoe 用标签 2026-09-10，内容未变，HiTahoe 的 8 个图标实测通过。芝士虎 0.3.32 用完整模型，跳过上游已废弃且缺附件的 v0.4.0。已修复新增 Ctrl+Shift+J 导致的绑定索引偏移，重建缓存后实测 ptue、快符、分号、Ctrl+U/V/Y。MacTahoe 仍由 HiTahoe 引用，芝士虎仍经 HM xdg.dataFile 链接到用户目录。检查器显式补这两个非顶层包。

**终端升级**

- 第 113～119 代已同步、构建、激活并整理为两个本地提交。`90a438c` 是带桌面通知、GUI 提权、Git 处理和 nh 原生确认的基础流程。`c07bd1c` 加入交互式预览。两版均独立构建通过。两端备份在 `refs/backup/nixos-before-squash-a1b6dce`、`refs/backup/nixos-before-english-7ff72f3`。已推送。
- [update.sh](modules/home/update/update.sh) 由用户手动运行，使用 Git 跟踪文件的工作区内容构造临时副本，包含未提交修改。只过滤 Nix 写入临时锁的提示行。nh 4.5.2 构建并保留动画，dix 3.0.0 比较运行系统与构建结果，发送中文桌面通知。其余终端提示统一英文。确认后用 nh 激活同一结果，NH_SUDO_ASKPASS 复用 Seahorse。取消、构建失败或预览期间当前系统变化时不写回锁。
- [preview.py](modules/home/update/preview.py) 使用 Python 标准库渲染 dix JSON。按窗口自动展开，手动选择优先。同版本体积和数量变化归 Changed，无 Minor 分组。两侧主版本严格对应才折叠 fish-completions 和 lib。j/k 移动，h/l 收起或展开，回车或点击切换，A 全部，Y 确认，N/Q 取消。nixi、dix-tui 仅临时试用。开新示例前关闭被替代的旧示例，保留用户正在运行的正式命令。
- 核对激活目标后才写回锁。升级期间 HEAD 或原锁改变则保留临时候选并提示路径。锁未变、初始工作区有修改、当前不在 main 或出现其他修改时跳过自动提交和推送。仅提交 flake.lock，抓取远端核实升级前基线一致后才推送本次提交。推送失败保留本地提交。
- **首次真实升级通过**。用户在第 124 代运行 update 并确认正常，激活第 125 代 `2iz9a0ws…`，仅提交并自动推送 flake.lock（`c77c3c5`），Arch 快进同步。nixpkgs `c4761e9`、HM `8f0de8f`、nix-packages `e0b4aa0`。运行系统与新锁求值结果一致，系统和用户无失败单元，QS 自动刷新后输入一致、零更新。此前已验证构建后取消及 18 种模拟流程。镜像曾有 TLS 和 HTTP/2 错误，持续复现再排查。
- **第 126 代**。新锁已包含 [Mission Center #607267](https://github.com/NixOS/nixpkgs/pull/607267) 的 nvtop 路径和 [QQ #607145](https://github.com/NixOS/nixpkgs/pull/607145) 的 Nettle 3 修复。移除两处本地覆盖（`f7e42e7`、`dfb513b`），原版包分别构建成功，librtmp.so 动态库解析通过。已同步、切换并核对可执行文件路径，未重新测试图形交互。
- **第 127 代**。两端同步 `f393b0a`，[flake.nix](flake.nix) 仅将 nixpkgs 改为 `git+https://github.com/NixOS/nixpkgs?ref=nixos-unstable&shallow=1`，保留原锁定版本。用户随后在 VM 运行 `update`，激活 nixpkgs `0a961f2`，提交 `d6ecd50`。升级时远端基线不同，脚本跳过推送。
- QS 仅提示输入变化时，`update` 仍构建并用 dix 比较完整系统。即使预览显示 `No package changes`，Y 仍执行切换，验证通过后按上述规则写锁、提交和推送。N/Q 取消并保留原锁。

**Quickshell 检查与缓存**

- 同一用户的 `check-updates` 和 `update` 共享 Nix 的 Git 缓存和下载锁，先启动的一方下载时另一方可能等待。实测 `c4761e9` → `0a961f2`，旧方式压缩包约 53 MiB，Git 首次浅克隆约 66 MiB，已有旧分支引用时增量仅 1.09 MiB。仅缓存指定提交时仍可能全量下载。VM 已验证分支引用、源码哈希和 QS 刷新。
- 第 120～124 代部署 [check-updates](modules/home/quickshell/check-updates.sh)，仅供 QS 服务 PATH 使用。刷新候选锁，离线求值两份[软件清单](modules/home/quickshell/check-updates.nix)，不改正式锁、不构建系统。缓存按主机存放于 ~/.cache/check-updates/，源码内容哈希包含锁和已跟踪的未提交修改，另对比候选锁及检查器路径。失败返回上次成功结果并标记过期。4 GiB VM 避免全库 nix search。
- `8dcd8bf` 扩至 162 项，涵盖系统与 HM 顶层包、内核、字体、Neovim 和 Yazi 工具、Yazi 插件、Fcitx5 插件、greetd、udiskie、nh、dix、MacTahoe 和芝士虎。本次 QS 检出 5 项，dix 含间接依赖共 9 项版本升级，统计口径不同。
- QS 两端 `1d20e87`，已推送。NixOS 仅输入变化时只显示图标，有包变化显示数量，无更新隐藏。每小时、网络就绪、恢复、锁文件变化后刷新。升级按钮以独立 systemd 用户服务启动 Kitty 交给用户操作。无独立新闻区，手动总结提示词包含输入范围和相关新闻检查。优先候选包 changelog，再按映射和主页推导。保留 Arch 更新、新闻与 pacman.log 监听，真机迁移完成后可考虑精简 Arch 专用映射。

**以后可选的升级项**

- GitHub Actions 定时检查更新，发生新变化时发 Telegram 通知。轻量方案复用 check-updates，完整方案用 nix build 或 nh 构建指定主机，保存 dix snapshot，再用 dix diff 比较新旧闭包。仓库锁与实际激活代可能不同，需考虑基线、推送去重、凭据、缓存和磁盘空间（第 124 代闭包约 11.8 GiB）。暂不实施，仍由用户手动升级。

### 19 · 真机硬件与多主机

- `8e5dab4` 为两端已有的格式化提交。`f5d829b` 在 flake 中用 mkHost 组合公共配置、主机模块和 HM。主机名、硬件、SSH 服务与授权公钥归入 [VM 配置](hosts/nixos-vm/default.nix)。已提交、bundle 快进同步、Alejandra 检查通过。VM 临时副本和正式仓库离线构建路径与运行代一致，无需切换。已推送。
- GK5S 当前 Intel 00:02.0 接 eDP 和背光，NVIDIA 01:00.0 接 HDMI 和两个 DP。Arch Niri 指定 NVIDIA renderD128，编号不可照搬。用户确认早前排障用的 nvme_core.default_ps_max_latency_us=0 无需迁移，未修改 Arch。当前只有内屏连接。
- [真机模块](hosts/hasee/default.nix) 在阶段 19 仅预备，阶段 21 使用独立 EFI 和实机 Btrfs 子卷生成硬件配置，已接入 flake 并保留 nixos-vm。
- `19cb37f` [Monique](modules/nixos/monique.nix) 上游 flake 1.1.1，禁用登录屏 Polkit 规则。只恢复 monitor_config_name = generated/monitors。布局交给 GUI，勿导入 profiles。已验证原装服务链接、ExecSearchPath、Niri 与 udev 识别。
- `e3c8688` [xremap](modules/nixos/xremap/) 上游 NixOS 模块负责 input、uinput 和用户服务，指定 --desktop niri。两个 Niri 专版未命中缓存，完整 pkgs.xremap 0.15.21 已验证缓存下载、配置和窗口查询，实机按键待测。Monique 与 xremap 由 flake 统一导入，默认开启，VM 显式关闭。未改已有输入版本。
- `e42aec7` [NVIDIA](modules/nixos/nvidia.nix) 按 hardware.nvidia.enabled 启用开放内核模块、/var/tmp 显存保存和非自由包放行。hasee 指定 NVIDIA 驱动、Niri PCI 路径、Intel 微码和媒体驱动。沿用公共亮度键、功耗档位、logind 默认合盖策略。临时占位磁盘求值通过，未构建或激活完整真机系统。
- 整理时保留前四个提交，将 f5d829b 之后八个提交按功能归为上述三个。两端旧历史在 refs/backup/nixos-before-stage19-86d06d2，最终文件树一致。三个提交逐个通过 Alejandra 和 VM 离线构建，结果均为当前运行代，无需切换。暂不引入 profiles，主机仍显式接入。
- `4d4b045` [自动导入](lib/import-modules.nix) 只扫描 modules/home 和 modules/nixos 第一层的 .nix 文件及含 default.nix 的目录。新文件需 git add。flake.nix 通过 specialArgs 和 home-manager.extraSpecialArgs 传入 importModules。21 个 HM 和 3 个系统模块及顺序不变。Alejandra 和 VM 离线构建通过，结果与第 126 代一致，未切换。两次提交合并后两端文件树不变，旧历史保存在 refs/backup/nixos-before-imports-bd9ef93。
- 双系统实际布局与引导见阶段 21。

### 20 · 备份恢复

- USB 盘约 465.8 GiB，三个 NTFS 分区未挂载，Storage 为 exFAT（UUID `D0C9-01F0`），盘点时可用 161.8 GiB，保留盘内已有资料。写入前重新确认设备和挂载点。仅保留需要的数据，不做完整家目录镜像。
- GitHub 可恢复的项目以远端为准。保留未推送提交、私有签名材料和必要的本地文件。项目说明和进度文档纳入各自仓库，敏感数据不入库。浏览器由用户同步，SSH 走 rbw，已有其他副本的手机备份和微信数据跳过。Neovim 的 lazy-lock.json 不迁移。
- **Atuin Shell 历史已验收**。Bitwarden 的 Atuin 恢复词与本机一致。已清理 7,855 条旧密钥记录、补入 870 条可读历史并重传。空目录下载、解密和重建得到 65,274 条命令，逐条比对无遗漏。不要重复强推。两份临时副本已删除。
- **[Atuin](modules/home/atuin.nix)**。Arch 18.30.0、VM 18.29.0 均启用 Threads 和 daemon 自动启动，默认保留工具参数和输出。交互运行 `sync-secrets` 时通过 `atuin doctor` 判断未登录，再从 rbw 读取凭据登录。Hub 登录后可能没有 session 文件。VM 登录及每 5 分钟后台同步已验证，首次索引需等待。登录前 VM 的 344 条命令中 336 条在 Arch 匹配，7 条无结束状态，另 1 条原因未明，未强制重传。
- **Codex 会话**。Arch 导入 1,202 个文件，306 个会话 ID 两端全部匹配，另有 893 个 guardian 文件和 3 个空文件。验证 VM 全文搜索和 `atuin resume` 按需恢复，Codex 用临时副本恢复一轮问答，未发送新消息。图片省略、输出可能截断，工具记录未在对话接口中完整显示。保留 Arch 原件，不另做会话归档。VM 的 Ctrl+T 等 Home Manager 修复 Fish 初始化遗漏 `threads.enabled`，不加临时绑定。
- **[Agent History 与 MCP](modules/home/codex.nix)**。HM 合并 Codex 设置后运行 `atuin setup --only --agent-history --agents codex`，Arch 用 chezmoi 的 run_onchange 脚本。不检查 hooks.json 是否已存在，实测安装器会合并其他 Hooks，重复执行不改文件。两端已验证信任状态和模拟命令记录，Ctrl+R 和上方向键默认只显示人工命令。Codex 启动 `atuin mcp`，默认七个工具均已加载，含反馈，沿用全局审批。未开启终端输出采集。
- **Codex**。V1 和全局 AGENTS.md 已移入回收站。V2 目录与 SQLite 在线快照于 2027-01-01 刷新，不加密、不上云。从移动盘在 VM 隔离恢复，Git 与 SQLite 校验通过，99 条记录、96 份会话摘要。Codex 0.180.0 用现有记忆配置向本机模拟接口注入摘要前 6,722 个字符，完整文件保留。临时目录已清理，原库校验值不变。配置交给 HM，重新登录，不迁移独立图片、缓存和会话数据库。
- **归档**。Qin Chat 私有 GitHub 仓库已从克隆验证，密码在 Bitwarden，明文及冗余副本已清理。Pixel 签名材料在 Bitwarden，代码仅本地提交。psygo、shannong 已由用户分开上传 Telegram。课堂笔记已存移动盘。Arch 芝士虎已更新到 0.3.32，旧词库不迁移。
- **项目**。已盘点 `~/Projects` 全部 18 个目录。catcoil、nixos、pixel-perfect-icons 的 main 已推送，Pixel 旧备份分支及 v0.4.18 标签仅本地保留，对应代码在远端历史中。deepsmarter 已有 Telegram 备份，how-pi-agent-works 与 react-learn 练习按用户选择跳过。chezmoi、Quickshell、Neovim 的 HEAD 与 GitHub 一致。
- **离线副本**。Storage 的 `Backups/` 与 Arch 的 `~/Backups/` 中两份归档逐一核对一致。`codex-memories-v2.tar.zst` SHA-256 为 `0aa79fcf4fa0905d2d313fb5997a5bf9b161a2c0b74453a8bd518d63d6f32f83`，`gnome-keyring.tar` 与现有密钥环文件一致，默认不恢复。截图、录屏和历史残留约 50 GiB 已移入回收站，未清空。

### 21 · 神舟 hasee 真机迁移（完成）

**磁盘与后备**

- Samsung 512 GB，Arch p1 EFI 和 p5 ext4 保留，p5 已离线缩至 275.94 GiB，文件系统及 GPT 校验通过，Arch 重启验收通过。NixOS 独用 p6 EFI 2 GiB 和 p7 Btrfs 198 GiB（@、@home、@nix）。见[硬件配置](hosts/hasee/hardware-configuration.nix)。按需只读访问 Arch。
- 内置盘默认仍为 Arch GRUB，NixOS 选 0000 Linux Boot Manager。安装时 0001 的 fallback 路径不存在，p6 的 EFI/BOOT/BOOTX64.EFI 副本已核对。未更改默认启动项。
- Storage、Ventoy 的 `Backups/arch-boot/` 是缩容前备份。HomeMaid 的 `~/.local/share/codex-migration/backups/gk5s-20270101-post-shrink/` 存有新增分区前后记录。**不要直接恢复缩容前或新增分区前的分区表。** 详细安装、分区与校验记录可查 `git show 38a9f50:PROGRESS.md`。
- HomeMaid 的 `~/.local/share/codex-migration/run remote-control start` 按需启动，未设自启。临时账号、状态和无远端仓库暂留。清理前核实需要保留的改动。神舟临时 SSH 已停，两个 connect.sh 和两个临时密钥目录已移入回收站，未清空。

**部署与验收**

- `8d2f4ac` 接入 hasee，`58e0535` 清理 VM 硬件配置。第 2 代重启验证 QS 解锁、密钥环、rbw、Mihomo、Atuin 和壁纸。睡眠唤醒、Wi-Fi、蓝牙扫描、功耗切换通过。首次 Atuin 下载曾漏导历史，用户执行 `atuin store rebuild history` 后恢复，原因未定。
- `13411b9` 修复 rbw 首次初始化顺序，`7c5363c` 限制密钥环操作超时。`2288722` 为 GNOME Keyring 50.0 回移[上游修复](https://github.com/GNOME/gnome-keyring/commit/8fb9c2a6325af1908facefbb03178194157ac2da)，升级离开 50.0 后核对上游并清理覆盖。`c03d669` 修正 Gist Raw 链接解析，`6b8c5bd` 为壁纸首图下载增加退避重试。
- 第 3 代轮询密钥环。第 4 代 `yx11hxpj…` 已激活，Home Manager 成功，系统和用户失败单元均为 0。`5d1e066` 在首次 QS 解锁后启动 Codex 和 sync-secrets。原 Niri 会话不会重跑启动命令，target 当时 inactive 符合预期。首次桌面解锁不保证密钥环已解锁。
- 2027-01-02 恢复 Codex V2。仅恢复记忆库时，缺少对应会话索引的旧记录未入选。通过 Atuin 恢复 99 个原 ID 和更新时间，保留本机 13 条会话索引。自动整合已完成，Arch 99 条和本机 4 条全部入选，103 份摘要、3 条手动记忆，SQLite 与 Git 校验通过。Atuin 回放有部分字段缺失，不能替代 Arch 原件。保留 `~/.local/state/codex-v2-restore.h0XOjxXQ/` 归档及回滚副本，勿重复导入。

### 22 · Mihomo（已完成）

用户已在独立仓库处理完 Mihomo 问题。新机首次初始化和就绪检查留到阶段 23。

### 23 · 新机初始化与联网（待开始）


#### P0 · 先核实可能丢失的线索

- **启动提示（已查）**。2027-01-01 三次启动均有 ACPI SAC1 越界、NVIDIA 01:00.3 下的 ucsi_ccg 探测超时，可能是屏幕闪过的错误。尚未确认实际功能影响，暂不屏蔽。当前系统和用户失败单元均为 0。
- **Polkit 启动顺序（已构建，未激活）**。三次启动 KDE 认证代理均因连不上显示服务失败 3～4 次后恢复。[home.nix](home.nix) 用 graphical-session.target.d/polkit.conf 的 Wants 和 Before 替代手写 .wants 链接，图形会话就绪后启动上游代理。hasee 构建、Alejandra 和 systemd-analyze --user verify 通过。真机 sudo 需密码，切换后用 systemctl --user show plasma-polkit-agent.service -p After 确认包含 graphical-session.target。下次自然重启查看 journalctl --user -b -u plasma-polkit-agent.service，确认首次启动成功并验证授权弹窗。
- **虎整自定义词**。用户发现自定义词未恢复。阶段 20 记录“旧词库不迁移”，需区分手工造词、自定义短语与自学习数据。[Rime 模块](modules/home/rime/default.nix) 只显式部署方案和两个补丁。先查原 Arch 数据、chezmoi 管理范围、备份和当前写入位置，找到后先保留副本，再决定如何合并和长期管理。

#### P1 · 安装到首次登录的联网与恢复

- **安装准备**。按用户可保证在 NixOS ISO 中通过手机共享代理联网来设计。梳理安装、重启、首次登录的下载顺序，核对 [首次登录逻辑](modules/home/secrets/default.nix) 和 [仓库克隆](modules/home/git-clone.nix)。评估在 ISO 阶段预取目标系统依赖、预置 QS 和 Neovim 仓库，并确认重启后能复用。列出仍需联网或解锁凭据的步骤。
- **验收场景**。重启后手机代理已撤、GitHub 无法直连、本机 Mihomo 尚未就绪，仍能进入桌面并完成代理初始化。中途断网后能续做，保留已有配置和成功步骤。
- **初始化与重试**。目前 `--first-login` 只检查四个模板文件。分别检查密钥配置、Mihomo 和 Atuin 完成状态，允许失败步骤单独重试，避免克隆失败跳过 Atuin 登录。保留激活时不交互的行为。
- **Neovim 解析器**。将 Tree-sitter 解析器安装纳入新机初始化，支持断网后重试。神舟已手动安装 `nix` 和 `ini`，验证了 home.nix 的 INI 注入高亮。其余解析器尚未批量安装。
- **就绪检查**。Mihomo 除服务状态外检查订阅节点、TUN 和实际联网。Atuin 首次同步后核对本地历史是否完整，异常时提示检查和按需重建，避免仅凭 store 条数自动重建。
- **等待和提示**。下载、联网和初始化等耗时操作显示正在做什么，设置合理超时，失败时给出可执行的重试提示。适合的后台失败用桌面通知，切换后提示哪些变更需要重新登录或重启。
- **低优先级**。真机稳定后再考虑 Disko、安装与恢复自动化。暂不改动分区。

### 24 · 日常体验与硬件功耗（待开始）

#### P1 · 常用应用和编辑器

- **默认浏览器**。用户曾遇到 Mod+B 打开 Chrome。当前本机 XDG 默认浏览器、HTTP、HTTPS 和 HTML 均为 Firefox。显式声明 Firefox 为默认，保留 [Mod+B](modules/home/niri/bindings.nix) 和 [会话自启动](modules/home/niri/default.nix) 动态读取默认值的逻辑。用全新用户环境验证快捷键、自启动、外部链接和 HTML 文件。
- **Firefox**。[home.nix](home.nix) 已安装 zh-CN 语言包，但用户看到英文界面。核对界面语言及 Firefox Sync 未恢复的 UI 偏好，列出可声明项和仍需手动设置的项目，避免覆盖同步数据。
- **Neovim**。在神舟日常配置下运行 `:checkhealth`，按实际功能缺失、可选依赖和无关提示分类，区分 NixOS 依赖与独立 Neovim 仓库的问题。
- **Telegram Desktop**。逐项核实中文界面、托盘图标和关闭媒体及文件自动下载能否声明式配置，记录限制和必要的手动步骤。

#### P2 · 外观恢复

- **头像**。追溯 chezmoi external 从 Gravatar 下载头像的规则，核对桌面读取路径，考虑离线首次登录及下载失败后的重试。
- **输入法皮肤**。旧皮肤未迁移。先比较简洁、带模糊效果或接近 macOS 的 Fcitx5 候选窗主题，核实 Niri 下的实际效果后再选。

### 25 · 数据备份、快照与同步（待开始）

- **P2 · Zoxide**。区分换机恢复和多机持续同步，比较导出导入、定期备份与云同步，检查路径差异、权重保留、并发写入和冲突处理。
- **P2 · 其他应用和 CLI**。盘点有价值的本地数据，区分应用自带同步、可声明配置、需备份或合并的状态，以及应排除的缓存和凭据。纳入虎整词库排查结论。

### 安装加速专题（P2，阶段 23 联网流程稳定后）

- 先按目标主机测缓存命中，列出需本地构建的包、下载量和耗时。区分 Nix 二进制缓存未命中与首次 Git 克隆失败。
- 根据实测结果评估 GitHub Actions 构建并上传 Cachix，核对构建资源、缓存信任、上传范围和成本。以 Mark Shot 为例，比较源码构建与现有 AppImage，验证安装端能命中缓存后再决定是否替换。与先前的定时更新通知分开评估。

### 其他待办

- 用户希望简单验收。蓝牙音频和托盘、ADB 和 MTP 实机连接、Fish 的 mrt 实际重启留到使用时再看，无需继续逐项测试。
- 下次自然重启后，QS 密码解锁再打开 Codex。如仍要求登录，先核对 `codex login status`、后台服务启动与密钥环解锁时间，不删除密钥环、不复制凭据。
- 阶段 26 按需评估多主机配置及 HomeMaid 接入。Arch 退役和回收磁盘空间待定。
