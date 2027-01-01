# NixOS 迁移进度

更新于 2027-01-01。阶段 21 神舟 hasee 基础验收完成，正在收尾。第 2 代启动，已 switch 到第 3 代。Arch GRUB 仍为内置盘默认，VM 上次为第 139 代。

## 下次从这里开始

**在 hasee 本机核对部署状态，确认后激活新配置。** 先核实两仓库 HEAD、工作区和暂存区。第 1～5 项已提交。第 6 项为临时修复，留给 Mihomo 独立会话复查，不在本阶段提交。推送另行处理。

文档提交前 NixOS main `5d1e066`，比本地 origin/main `4036f79` 领先 8 个提交，未推送。`flake.lock` 未变，当时工作区仅 `PROGRESS.md` 有修改。私有 `~/.config/mihomo` master `986161a` 仅 `mihomo.yaml` 有修改。两仓库暂存区均为空。

- 完整系统已构建，尚未切换。确认激活方式后核对系统代和用户服务。首次解锁流程及 Codex 免登录留到下次自然重启验证。
- 恢复 Codex V2 记忆前核对备份校验值并保护本机新增数据。当前仅挂载 Ventoy，归档在移动盘 Storage 和 Arch 的 `~/Backups/`，见阶段 20。Arch p5 未挂载。
- 核实后清理临时连接脚本。收尾时核对两仓库推送及 Arch、VM、HomeMaid 同步范围，排除 .codex-attachments。保留 Arch 双系统和 HomeMaid Remote 后备。优化项放在收尾后处理。

## 工作方式

- 用户亲自执行 `update` 和 `nix flake update`，包括指定输入更新。先解释命令，等用户完成后再比对和同步锁文件。学习升级流程时也留给用户执行整套系统的预览、构建和回滚。
- Arch 的 `~/Projects/nixos` 是 Git 主仓库。虚拟机的 `~/Projects/nixos` 也是 Git 仓库。同步前核对两端 HEAD 和工作区，已推送提交快进同步，未推送提交可用 Git bundle 快进同步。不要覆盖用户改动。配置改动、同步、构建、激活、提交分别记录。
- 用户喜欢中文、简洁解释原理和取舍、并排比较写法。常规修改由助手直接检查、编辑、同步、构建、切换并验证系统代和运行效果，简述关键命令。重要改动先讨论，等用户确认后再切换。系统升级仍由用户亲自操作。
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
- 倾向先并行，保留 Arch GRUB，NixOS 独立 EFI 与 systemd-boot，通过固件选系统，家目录分开，按需只读访问 Arch。当前仅一块内置 SSD，1 GiB EFI、475.9 GiB ext4。缩容前须验证备份、核实 GRUB 启动项几何信息与现分区不符的原因及双 EFI 可用性。移动硬盘实测容量见阶段 20。稳定后可全盘重装验证恢复，届时考虑 Disko。均未实施。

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

### 21 · 真机安装

- Arch 的两份 Atuin 临时文件已按确认删除，保留回收站。移动盘 Storage 和 Ventoy 的 `Backups/arch-boot/` 均有 GPT、sfdisk 分区表、布局、UEFI 记录、完整 /boot 归档与 SHA256SUMS，双份已校验，GPT 在临时稀疏镜像恢复比对通过。仅用于故障处理，缩容后不可直接套用旧分区表。Ventoy 有 ArchISO 2026.09.01 和 NixOS Minimal 26.11.4395.32495c760d5d，后者下载与读回校验通过，实机启动待验。
- 神舟 Samsung MZVLB512HAJQ-000L7，512110190592 字节，GPT ID `ea09f119-5acf-4afe-84d5-1bed04bf5ecc`。2027-01-01 用户确认后在 ArchISO 离线缩容。p5 从 475.94 GiB 缩至 275.94 GiB，512 字节扇区范围 `2099200–580784127`（含两端），长度 578684928 扇区，ext4 为 72335616 个 4096 字节块。p5 的 PARTUUID `100514c9-308a-4b57-8576-9725c55eb822` 和文件系统 UUID `407fe35d-b49c-48db-8fd3-1dbeab136c27` 均未变。连续空闲区从 `580784128` 到 `1000215182`，含本次腾出的 200 GiB 和原有尾部 655 扇区。
- 缩容后首次只读复检发现 17 个未引用块仍标作占用，修改 GPT 前已暂停。在内存元数据镜像复现、演练后用 e2fsck -p 修正，核对 2208 个块组的有效位图和计数一致。随后仅缩短 p5，主备 GPT 与演练逐字节一致，最终 e2fsck -fn 通过。p1（1 GiB）整分区 SHA-256、UEFI 启动顺序与原引导项未变。历史移动分区解释了 GRUB 的旧几何信息。NVMe 介质错误 0，累计错误数 887004 未增加，读取到的两条为 Invalid Field in Command。实际修复的撤销记录仅在 ArchISO 内存中，重启即失效。
- **缩容后 Arch 验收**。神舟重启回 Arch，用户确认桌面、浏览器、输入法、家目录和项目正常。截图核实 p5 ext4 挂载到 /，df 显示 272G、可用 77G，p1 vfat 挂载到 /boot，系统级失败单元为 0。Arch 的 wlp5s0 为 192.168.31.151，未单独查看本次 Arch 启动的内核日志。ArchISO 临时环境和修复撤销记录已随重启失效。
- **Live 已验证**。神舟从 Ventoy 以 UEFI 启动 NixOS Minimal 26.11.4395.32495c760d5d，wlp5s0 为 192.168.31.151。HomeMaid 已对照屏幕核实主机指纹，临时公钥登录 nixos 和 sudo -n 通过。当前会话的 SSH 文件在 HomeMaid 的 `/tmp/gk5s-live.e5gnJIJy/`，使用独立 known_hosts 严格检查，重启 Live 后须重新核实和授权。一次性公钥服务已关闭。接通电源，时钟已同步。仅见 Ventoy 和目标内置盘，p1、p5 均未挂载，盘型号、GPT ID、分区与空闲区符合记录，sfdisk 和 sgdisk 校验均通过。BootOrder 为 0004（Ventoy）、0002（GRUB）、0003（UEFI OS）。未写入内置盘或修改引导项。
- **联网**。Live 直连官方缓存、清华和上交镜像的 nix-cache-info 均成功。GitHub API 可达，nixpkgs 的 git ls-remote 直连 25 秒超时。SSH 加 `-R 127.0.0.1:17890:127.0.0.1:7890`，Live 仅该次 Git 命令用 `-c http.proxy=http://127.0.0.1:17890` 查询成功，分支与锁均为 0a961f2。转发已关闭，完整下载待验。
- **分区已完成**。用户确认后仅在三星盘 p5 后新增 p6、p7。HomeMaid 的 `~/.local/share/codex-migration/backups/gk5s-20270101-post-shrink/` 下 before 和 after 分别为缩容后新增分区前、后的 GPT、布局、引导记录和校验文件，均已校验。before 的 GPT 在内存稀疏镜像恢复后逐字节一致，实盘新 GPT 与演练逐字节一致，sgdisk 和 sfdisk 校验通过。Arch p1 整分区 SHA-256、p1/p5 分区记录、UEFI 记录均未变，Arch 两个分区保持未挂载。**不要恢复 before 或缩容前的表**。
- **实机挂载**。p6 独立 EFI 2 GiB（扇区 580784128–584978431，FAT32，UUID `F8B2-623B`）挂到 /mnt/boot。p7 Btrfs 198 GiB（584978432–1000214527，UUID `2792db8e-daba-4f1b-b65e-76f226f15d00`）的 @、@home、@nix 分别挂到 /mnt、/mnt/home、/mnt/nix，compress=zstd:3、noatime，尾部保留 655 扇区。fsck.fat -n 和 btrfs check --readonly 通过。创建时 umask 077 使子卷为 0700，已修为 0755 并实测普通用户可访问，EFI 保留 0700。
- **真机接入**。HomeMaid 临时仓库已导入实机生成的 [硬件配置](hosts/hasee/hardware-configuration.nix)，启用 hasee 和原 nixos-vm。锁定的 Alejandra 6.1.0 检查通过，两个系统均求值成功。用户确认后在 Live 执行 `nixos-install --root /mnt --flake /run/gk5s-c866f592/repo#hasee --no-channel-copy --no-root-password --max-jobs 4 --cores 3`。第 1 代为 `/nix/store/pvypwdvkizazx62f9hx37jxq65rv3mql-nixos-system-hasee-27.05.20261229.0a961f2`，与求值结果一致，内核 6.18.71。锁未改，未提交或推送。
- **安装统计**。北京时间 18:37:46–18:46:17，含校验与换源共约 8 分 31 秒。前两次受上交域名解析、官方缓存慢和中科大限流影响，中断下载后临时调整 NIX_CONFIG，复用目标 Store。第三轮清华优先、上交 ftp 直达备用，耗时 5 分 23 秒。远程缓存去重 1527 条，清华 1483、上交 43、官方 1，压缩文件合计 3.63 GiB。642 个本机任务含 8 个固定输出下载，明确编译原生代码的有 qml-niri 和 nvidia-settings。Linux 和 NVIDIA 开放内核模块命中缓存。系统闭包 13.81 GiB，按 NAR 大小 77.8% 直接来自远程缓存。HomeMaid 上述备份目录的 install/ 保存两个 CSV、计时和 EFI 记录。
- **引导核验**。systemd-boot 已写 p6，安装器生成 0000 Linux Boot Manager 和 0001 Fallback Linux Boot Manager，已将 BootOrder 调回 0004,0002,0003,0000,0001。前者文件已与系统包核对，后者指向的 systemd-boot-fallbackx64.efi 当前不存在，首次选 0000。p6 的 EFI/BOOT/BOOTX64.EFI 副本与主加载器一致。内核、initrd 已对照第一代逐字节验证，fstab 与四个挂载一致，Arch p1 校验值、原有引导项和 GPT 均未变。
- **首次登录**。Live 当前 Wi-Fi 配置已保存在新系统中，仅 root 可读。已预置并验证 bingo 的 Neovim（b8dd65f）、Quickshell（7006970）和 ~/Projects/nixos（4036f79 加未提交修改），未复制临时 SSH 授权。用户已在神舟本机设置密码并核实账号状态。重启后首次自动登录会锁屏，需实测解锁、联网、桌面与 Home Manager。
- HomeMaid 的 `~/.local/share/codex-migration/` 下，`run` 启动独立 Codex 0.180.0，`state/` 存放登录和会话，`nixos/` 链接到 HomeMaid 的 `~/Projects/nixos`，这是 Arch main 的临时 Git 副本（无远端）。手机 Remote 独立操作已验收。HomeMaid 有线 192.168.31.22 到神舟 ArchISO 的 wlan0 192.168.31.152 临时 SSH 已验证，地址可能变化，重启后重新核实。按需在 HomeMaid 运行 `~/.local/share/codex-migration/run remote-control start`，未设开机自启。迁移结束再停用 Remote、退出临时账号并清理，先同步需要保留的改动。
- HomeMaid 的 /etc/mihomo/config.yaml 已从 Arch 同步订阅和节点组，保留原 DNS、TUN、监听和分流规则。旧配置在同目录 config.yaml.before-codex-20270101-170908。服务重启、订阅刷新和登录网络验证通过，用户无需恢复原节点。未修改 HomeMaid 的 NixOS 配置。重构、是否纳入 HomeMaid 和用户数据快照留到真机稳定后讨论。

#### 21 · 首次登录排障与恢复（基础验收完成）

- **rbw 和密钥环**。首次设置 base_url 报 ENOENT，重试后 pinentry 又因密钥环读写卡住 120 秒。用户通过密码标准输入登录并解锁，4 把 SSH 密钥可用。两个独立原因和修复见下方提交记录。
- **sync-secrets**。解锁后报 Invalid MihomoConfig Gist URL，旧脚本把 /raw/ 后的文件名当 ID。[mihomo.nix](modules/home/mihomo.nix) 已兼容 Raw 链接和尾斜杠。首次 ssh.github.com 解析不稳，核对官方公钥后仅本次指定 IP 严格验证 SSH 443，单独运行修正的克隆逻辑成功，配置 0600。联网恢复后用户重跑完整 sync-secrets 成功。已有仓库会跳过克隆。
- **Mihomo 首启**。服务 active 时仍在下载 GeoSite.dat 和 GeoIP.dat。TUN 出现后四个订阅仍全部 DNS 失败，0 节点。订阅走 DIRECT，但默认 DNS 依赖代理。神舟私有 ~/.config/mihomo/mihomo.yaml 在 nameserver-policy 指定四个订阅域名使用已有国内 DoH，重启后得到 103 个节点。7890 代理正常，mixed TUN 访问百度、Google、Atuin 全超时。控制接口切 gVisor 后均通，已写回 stack: gvisor。未改防火墙，mixed 具体原因未定。私有备份 ~/.local/state/mihomo-backups/before-provider-dns.yaml。独立仓库未提交推送，开机自启验证见下方。
- **Atuin**。用户执行 atuin sync 后 store 有 65,889 条 history 记录，本地仅 15,724 条。atuin store verify 解密通过，用户执行 `atuin store rebuild history` 后本地 65,884 条，store 65,890 条。记录与命令计数不同，未逐条比对。18.29.0 按本次下载 ID 增量导入，遗漏原因未证实。Threads 308 个会话。交接前 status 一次超时，复查正常，最近同步 20:14:30。
- **壁纸**。首次 Wallhaven 超时或连接重置，旧脚本返回成功。联网后定时器已补齐 current.jpg、current.id 和 24 张候选图。[wallpaper](modules/home/wallpaper/) 的 default.nix、wallpaper.sh 改为无首图失败时 systemd 每 2 分钟重试。模拟断网、空结果、恢复首图、已有图断网通过。上述四个修复文件已在第 2 代激活。
- **交接环境**。系统和用户失败单元均为 0。HomeMaid 脚本下载服务已关闭。临时 sshd 授权文件放 /tmp 被严格权限检查拒绝，改放家目录后成功。神舟 ~/connect.sh、/tmp/connect.sh 属临时脚本，收尾核实后清理。

- **第 2 代重启验收**。QS 密码解锁后 login 集合已解锁，SSH 首次请求触发 rbw 自动解锁，4 把密钥可用。Mihomo 开机自启，Meta 路由及国内外连接正常。Atuin 自动同步、壁纸显示和 24 张候选图通过。
- **硬件**。Niri 和 QS 使用 GTX 1660 Ti，i915 和 iwlwifi 已加载。用户实测睡眠唤醒正常，日志确认 20:43:39 挂起、20:43:48 返回。Wi-Fi 已连接，蓝牙开启，电池可读，内置音频输入输出已识别。实测三档功耗切换，CPU EPP 随之变化，已恢复 balanced。
- **第 3 代 Codex**。第 2 代开机后用户需重新登录。login 集合和 Codex 条目均创建于重启前，和首次创建集合的 D-Bus 问题不同，daemon 于 20:38:17 启动，QS 于 20:38:33 解锁密钥环，怀疑启动过早。已修改 [codex.nix](modules/home/codex.nix)，Type=exec 等待 login 解锁后启动 daemon。脚本构建、模拟及当前解锁状态测试通过。用户已 switch，服务 20:44:49 启动成功，当前 Codex 正常。重启后能否复用登录待验。

- **外设和分流**。用户确认蓝牙可扫描，按意愿跳过音频和托盘细测。Ventoy exFAT 分区已挂载，GVfs 可见。用临时静音 MP3 和 FLAC 测试内嵌封面，gst-audio-thumbnailer 均输出 128×128 PNG。ADB 37.0.1 已安装，系统自带 Android uaccess 规则，GVfs MTP 监视器可激活，尚未接手机。Mihomo 控制接口实测百度 GeoSite 直连、Google GeoSite 走代理，均返回 200。

#### 21 · hasee 本地提交与首次初始化排障

- **第 1 项**。`8d2f4ac` 接入 hasee，移除未用参数及重复的 Intel 微码设置。隔离求值确认微码开启，输出与第 1 代一致。`58e0535` 清理 VM 硬件模块未用参数，VM 输出路径不变。四个挂载点和格式已核对。
- **第 2 项，rbw 初始化**。`13411b9` 修改 [render.py](modules/home/secrets/render.py)。rbw-ng 1.24.0 在写好 base_url 后连接 socket 并尝试关闭代理，strace 复现首次读取 pidfile 早于代理创建。先设置 pinentry 等待代理响应，再写 base_url，email 仍最后写以便中断重试。独立套接字和真实 rbw-agent 连续 30 次冷启动、配置权限与重复运行检查通过。
- **密钥环**。`2288722` 在 [configuration.nix](configuration.nix) 为 GNOME Keyring 50.0 回移[上游修复 8fb9c2a](https://github.com/GNOME/gnome-keyring/commit/8fb9c2a6325af1908facefbb03178194157ac2da)。自动登录后 PAM 首次创建 login 集合，原版未向 D-Bus 注册对象，能列出却读不到 Locked。补丁版单包构建成功，空家目录、独立 D-Bus 模拟 PAM 向同一守护进程解锁，原版复现，补丁版立即可读写。升级离开 50.0 时补丁自动停用，需核对新版是否已合入并清理覆盖。未改登录流程，未动真实凭据。
- **超时保护**。`7c5363c` [rbw-pinentry](packages/rbw-pinentry.nix) 对 lookup 和 store 分别限时 5 秒，再给 1 秒退出。读取失败回退 Qt，缓存失败告警后继续登录。命中、失败和阻塞模拟通过，第 2 代起已激活。
- **第 3 项**。`c03d669` [Mihomo](modules/home/mihomo.nix) 沿用 chezmoi 按斜杠取第 5 段的写法，保留 ID 校验。8 个用例、ShellCheck 和 Nix 语法检查通过。
- **第 4 项**。`6b8c5bd` [壁纸](modules/home/wallpaper/) 无首图时下载失败返回非零，由 systemd 以 15 秒、30 秒、1 分钟、2 分钟、4 分钟封顶重试。已有图时网络失败仍等正常轮换。hasee 服务求值、Alejandra 和临时 oneshot 缩时测试通过。
- **第 5 项**。`5d1e066` [Niri](modules/home/niri/default.nix) 首次 QS 锁屏成功退出后启动 `session-unlocked.target`。[Codex](modules/home/codex.nix) 和 [sync-secrets](modules/home/secrets/default.nix) 分别通过 WantedBy、PartOf 接入，注销随图形会话停止。浏览器和 Telegram 保留提前启动。该 target 表示完成首次桌面解锁，PAM 密钥环模块可选，不保证密钥环一定解锁。hasee HM 构建、VM HM 求值、Niri 校验及临时单元模拟首次解锁、重复触发、注销通过。
- **第 6 项，私有 Mihomo 临时修复**。尚未细审，保留未提交、未暂存，用户另开会话排查。解析 YAML 对比确认仅新增四个订阅域名的策略，复用已有国内 DoH，并将 TUN 从 mixed 改为 gVisor。权限 0600，服务 active，Meta 路由正常。新机克隆和其他副本不会自动获得这两处本地改动。
- **部署边界**。hasee 完整系统已离线构建成功（`yx11hxpj…`），尚未激活。第 3 代仍用 Codex 轮询、旧版 Raw 链接修复和固定 2 分钟重试，尚无 rbw 初始化顺序修复和 GNOME Keyring 补丁。切换前确认，当前 Niri 会话不会重跑启动命令，切换后核对 target 和 Codex 状态。第 2 项精简前历史在 `refs/backup/nixos-before-shorten-e5b7af1`。
- **Arch**。首次启动期间 Nautilus 曾读写挂载 p5，20:26 正常卸载，交接时 p1、p5 均未挂载。未核实具体文件有无改动。

### 收尾后再优化

- **新机联网**。解决代理尚未初始化时 QS 和 Neovim 首次克隆依赖直连 GitHub 的问题，减少人工预置。
- **初始化与重试**。目前 `--first-login` 只检查四个模板文件。分别检查密钥配置、Mihomo 和 Atuin 完成状态，允许失败步骤单独重试，避免克隆失败跳过 Atuin 登录。保留激活时不交互的行为。
- **就绪检查**。Mihomo 除服务状态外检查订阅节点、TUN 和实际联网。Atuin 首次同步后核对本地历史是否完整，异常时提示检查和按需重建，避免仅凭 store 条数自动重建。
- **等待和提示**。下载、联网和初始化等耗时操作显示正在做什么，设置合理超时，失败时给出可执行的重试提示。适合的后台失败用桌面通知，切换后提示哪些变更需要重新登录或重启。
- **低优先级**。真机稳定后再考虑 Disko、安装与恢复自动化。暂不改动分区。

### 其他待办

- 用户希望简单验收。蓝牙音频和托盘、ADB 和 MTP 实机连接、Fish 的 mrt 实际重启留到使用时再看，无需继续逐项测试。
- 下次自然重启后，QS 密码解锁再打开 Codex。如仍要求登录，先核对 `codex login status`、后台服务启动与密钥环解锁时间，不删除密钥环、不复制凭据。
- 提交整理后再处理 Codex V2 记忆恢复（见阶段 20）和临时文件清理。神舟 `~/connect.sh`、`/tmp/connect.sh` 仍在，未清理。sshd 服务未运行，22 端口无监听。

## 换会话约定

用户说“更新进度文档，准备换会话”时核实状态，原地更新本文件，压缩已完成阶段后停在交接点。用户执行 `/new`，在本仓库说“继续 NixOS 迁移”。专题排障也只用本文档，写明主线返回点。
