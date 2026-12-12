<p align="center">
  <img src="docs/images/cover.webp" alt="NeroNet" width="100%">
</p>

<h1 align="center">NeroNet</h1>

<p align="center">
  让已登录的 QQ（Windows、Linux）作为 OneBot v11 实现端运行<br>
  只管收发，机器人交给你喜欢的框架
</p>

<p align="center">
  <a href="../../releases/latest">下载</a> ·
  <a href="#快速开始">快速开始</a> ·
  <a href="#linux-和-docker">Linux / Docker</a> ·
  <a href="docs/PHONE.md">只用手机部署</a> ·
  <a href="docs/DEPLOY.md">部署说明</a> ·
  <a href="docs/KNOWN_LIMITS.md">已知限制</a> ·
  <a href="#接入机器人框架">接入 AstrBot / qq-bridge</a> ·
  <a href="#许可">许可</a>
</p>

<p align="center">
  <img alt="版本" src="https://img.shields.io/badge/version-2.3.0-a83650">
  <img alt="平台" src="https://img.shields.io/badge/platform-Windows%20x64%20%7C%20Linux%20x64%20%7C%20Linux%20ARM64-555">
  <img alt="协议" src="https://img.shields.io/badge/OneBot-v11-555">
  <img alt="许可" src="https://img.shields.io/badge/license-NeroNet%20License-555">
</p>

---

## 简介

NeroNet 让一个已登录的 QQ 作为 **OneBot v11** 实现端运行：QQ 消息作为 OneBot 事件推送，OneBot 动作由这个 QQ 执行。它只负责收发，聊天和插件交给 [AstrBot](https://github.com/AstrBotDevs/AstrBot)、[qq-bridge](https://github.com/Derpyu520/qq-bridge) 等 OneBot 客户端。支持 Windows x64、Linux x64、Linux ARM64 和 Docker。

- **解压即用**：带 Node 的包解压后运行 `start.bat`，不用安装，不用写配置。
- **标准协议**：HTTP、正向 WebSocket、反向 WebSocket、HTTP POST，可同时开启多个。
- **不挑 QQ 版本**：遇到新的 QQ 版本，首次启动时自动识别。
- **功能齐全**：消息收发、群管理、好友和加群申请、群公告、群文件、精华消息、表情回应、QQ 空间等，也可以用脚本添加自定义动作。
- **默认可用**：动作默认开放，群管理、凭据等敏感操作需要手动开启。
- **自动恢复**：QQ 重新登录或连接中断后自动重新接入；失败时写明原因和处理办法。
- **管理界面**：在浏览器里查看状态、配置服务、看日志、调试动作，默认只允许本机访问。
- **只用手机部署**：在 Linux 云服务器的网页终端运行一行命令，自动装好 QQ、NeroNet 和 AstrBot，日常在 QQ 里管理，见 [手机部署](docs/PHONE.md)。
- **安卓手机直接运行（实验性）**：在 Termux 的 Ubuntu（PRoot）里运行 Linux QQ 和 NeroNet，不需要服务器，见 [PRoot 教程](docs/PROOT.md)。

## 下载

在 [Releases](../../releases/latest) 页面下载：

| 文件 | 大小 | 适合 |
|---|---|---|
| `NeroNet-2.3.0-win-x64-with-node.zip` | 约 37 MB | Windows，**推荐**。附带官方 Node.js 24.22.1，解压即可使用 |
| `NeroNet-2.3.0-win-x64.zip` | 约 4 MB | Windows，已经安装了 Node.js 24（x64）的电脑 |
| `NeroNet-2.3.0-linux-x64-with-node.tar.gz` | 约 48 MB | Linux x64，**推荐**。附带 Node.js 24.22.1 |
| `NeroNet-2.3.0-linux-x64.tar.gz` | 约 5 MB | Linux x64，已经安装了 Node.js 24 的机器 |
| `NeroNet-2.3.0-linux-arm64-with-node.tar.gz` | 约 47 MB | Linux ARM64，**推荐**。附带 Node.js 24.22.1 |
| `NeroNet-2.3.0-linux-arm64.tar.gz` | 约 5 MB | Linux ARM64，已经安装了 Node.js 24 的机器 |
| `NeroNet-2.3.0-docker.zip` | 很小 | Docker 构建文件（x86-64 和 ARM64 通用），不含镜像 |
| `install-docker.sh` | 很小 | Linux 服务器一行安装（Docker），见 [手机部署](docs/PHONE.md) |

同一平台的两个包只差一个 Node.js。Releases 页面列出了每个压缩包的 SHA-256；解压后包内每个文件的 SHA-256 在 `SHA256SUMS.txt` 里，启动时会自动核对。

## 运行要求

| 项目 | 要求 |
|---|---|
| 系统 | Windows 10 或 Windows 11（64 位） |
| QQ | Windows 版 QQ，不随包附带。可以先启动 NeroNet，再登录机器人 QQ |
| Node.js | 24（x64），本版本用 24.22.1 构建和测试。带 Node 的下载包已附带 |
| ffmpeg | 可选。只在发送 MP3、OGG 等非 WAV/SILK 音频、生成视频封面、语音转码时需要；可以在管理界面「数据与格式」里一键安装 |

## 快速开始

1. 下载 `NeroNet-2.3.0-win-x64-with-node.zip`，解压到自己的用户目录下的一个文件夹，例如 `C:\Users\<用户名>\NeroNet`（多人使用的电脑上，不要放在 `D:\` 这类所有账户都能修改的位置；NeroNet 第一次启动时会把 data 文件夹设为只有当前用户可以访问）。解压前可以在 zip 的“属性”里勾选“解除锁定”；否则第一次双击 start.bat 时 Windows 可能提示“无法验证发布者”，点“运行”即可。
2. 登录机器人 QQ。也可以先启动 NeroNet 再登录，NeroNet 会在 QQ 登录后自动接入。
3. 双击 `start.bat`。窗口里会显示接入的 QQ 进程、当前状态和管理界面地址：

   ```
   NeroNet 已启动。状态：已就绪
     机器人 QQ 进程：1234（电脑上唯一运行的 QQ）
     管理界面：http://127.0.0.1:5099
     初始密码：C:\Users\<用户名>\NeroNet\data\webui-initial-password.txt（首次登录后请修改，修改后这个文件会自动删除）
     数据目录：C:\Users\<用户名>\NeroNet\data
     停止：运行 stop.bat
   ```

4. 打开 `http://127.0.0.1:5099`，用初始密码登录，阅读并确认使用须知和数据说明，然后在「安全与访问」里修改密码。
5. 首次启动已经自动建好两个只监听本机的 OneBot 服务：HTTP `127.0.0.1:3000` 和正向 WebSocket `127.0.0.1:3001`，访问令牌在管理界面「OneBot 配置」里查看。把你的机器人框架连上去即可。

停止时双击 `stop.bat`。配置、消息库和日志都保存在 NeroNet 文件夹的 `data` 目录里，窗口关掉后 NeroNet 仍在后台运行。

### 电脑上有多个 QQ

NeroNet 按账号接入机器人 QQ，不会接入其他账号的 QQ。

- 第一次接入后，NeroNet 会记住机器人账号（保存在数据目录），以后只接入这个账号登录的 QQ。
- 还没有记住机器人账号、同时有多个 QQ 在运行时，打开管理界面的「QQ 账号与连接」，在机器人账号那一行点「设为机器人」。设置后不能更改；要换机器人账号，请使用新的数据目录。
- 识别不出账号时（例如 QQ 还没有登录完成），也可以用启动参数指定进程，见 [部署说明第 3 节](docs/DEPLOY.md)。

### 机器人 QQ 重启或掉线

机器人 QQ 退出后重新登录，NeroNet 会自动重新接入，不需要重启 NeroNet。接入后会核对账号，登录的不是绑定的机器人账号时不会使用。

NeroNet 与 QQ 之间的连接意外中断时，也会在几秒到十几秒内自动恢复，期间管理界面和 OneBot 服务暂时不可用。中断那一刻正在发送的消息不会自动重发。

## Linux 和 Docker

Linux 版与 Windows 版是同一个应用：OneBot 服务、动作、管理界面、AstrBot 和 qq-bridge 的接入工具都相同，只是 QQ 侧的组件和启动方式不同。每个 Linux 包里都有自己的 README 和部署说明，下面只列要点。

| | Linux（x64 / ARM64） | Docker |
|---|---|---|
| 系统 | glibc 2.35 或更新（Ubuntu 22.04、Debian 12 及以后）；用 `uname -m` 区分：`x86_64` 用 x64 的包，`aarch64` 用 arm64 的包 | x86-64 或 ARM64 的 Docker，在哪种机器上构建就得到哪种镜像 |
| QQ | 官方 Linux QQ，架构与系统相同（x64 用 `amd64` 的 deb，ARM64 用 `arm64` 的 deb） | 构建时自备官方 Linux QQ deb 包 |
| 显示 | 桌面会话，或服务器上的 Xvfb | 镜像内置 Xvfb，第一次通过 VNC 扫码登录 |
| 启动 | 解压后运行 `./start.sh`：NeroNet 带着自己的组件启动 QQ（QQ 已在运行时会正常重启一次），在 QQ 窗口里登录机器人账号即可 | `docker build` 后 `docker run`；**登录前先勾选“自动登录”**，以后重启容器不用再扫码 |
| 停止 | `./stop.sh`，QQ 继续运行，下次启动直接接入 | `docker stop`，先正常停止 NeroNet，再退出 QQ |
| 接入 | `integrations/astrbot/connect-astrbot.sh`、`integrations/qq-bridge/connect-qqbridge.sh` | 容器里的 OneBot 服务默认只监听容器自己的 `127.0.0.1`；从容器外接入时，先在管理界面把监听地址改成 `0.0.0.0` 并保留访问令牌 |

和 Windows 版相比，Linux 版的不同之处：

- QQ 退出（包括“退出账号”）后，NeroNet 会自己重新启动 QQ，不限次数；登录后自动接回。
- 一个 Linux 用户只管理一个机器人 QQ；多个机器人请用不同的 Linux 用户。
- 组件在 QQ 启动时加载，所以接入一个已在运行的 QQ 需要把它重启一次（NeroNet 会自动进行，也可以关闭）。
- 识别 QQ 的结果保存在 `~/.cache/NeroNet/binding-cache`。

Docker 镜像不直接提供，需要用 `NeroNet-2.3.0-docker.zip` 里的构建文件自己构建，用法见其中的 README。`install-docker.sh` 会自动完成构建、扫码登录和 AstrBot 接入，只有手机时见 [手机部署](docs/PHONE.md)。

## 接入机器人框架

| 框架 | 项目主页 | 接入指南 |
|---|---|---|
| AstrBot | [GitHub](https://github.com/AstrBotDevs/AstrBot) · [官网](https://astrbot.app) · [文档](https://docs.astrbot.app) | [integrations/astrbot](integrations/astrbot/README.md)：一条命令写好 NeroNet 和 AstrBot 两边的配置，支持同机、跨机器和 Docker |
| qq-bridge + DeepSeek Harness | [GitHub](https://github.com/Derpyu520/qq-bridge) | [integrations/qq-bridge](integrations/qq-bridge/README.md)：附带适配器和配置脚本，支持 DSH Web 和桌面客户端 |
| 其他 OneBot v11 客户端 | | 连接 NeroNet 的 HTTP 或 WebSocket 服务即可；需要群管理等手动开启的动作时，见 [部署说明第 8 节](docs/DEPLOY.md) |

AstrBot 和 qq-bridge 都是独立的第三方项目，与 NeroNet 没有关联，各自按自己的许可提供。

## 测试情况

- **QQ 版本**：NeroNet 不限定 QQ 版本，遇到新版本会先识别再接入。Windows 版测试过的是 QQ 9.9.25 及以后的版本，更早的版本请先更新 QQ。QQ 以后的版本如果改动了内部结构，可能识别不了，这时会显示原因，不会带着问题运行；可以先把 NeroNet 更新到最新版本再试，或者[提交 issue](../../issues)。
- **Windows**：2.2.2 的发行包在 QQ 9.9.37 上测试了登录、接入和动作，2.2.1 测试了全部动作和空闲占用（入站消息和回复在 2.2.0 上测试过）；QQ 9.9.31 至 9.9.38（测试版）测试了识别、接入和消息收发；Windows 10 22H2 测试了识别。
- **Linux x64 和 ARM64**：2.2.2 的发行包在 x64 Docker（Linux QQ 3.2.35）和 ARM64 PRoot（Linux QQ 3.2.36-55173）上测试了登录、接入和动作；2.2.1 的发行包测试了全部动作和空闲占用：x64 在 Docker 里（Linux QQ 3.2.36 测试版，以及 QQ 自动更新后的 3.2.36-55173），ARM64 在 PRoot 里（Linux QQ 3.2.35）；2.2.0 在 Ubuntu 24.04 上另外测试了入站消息和回复。更早版本的发行包分别在 Ubuntu 24.04 和 Linux QQ 3.2.35 上完整测试：全部动作（消息、媒体、文件、转发、互动、QQ 空间、群管理、群公告、好友和加群请求）、入站消息和回复、断网恢复、QQ 退出或被挤下线后的自动重新接入、更新换版本、管理界面、AstrBot 和 qq-bridge 的接入，消息走向在 QQ 的两种内部通道上都测过。x64 还在 Linux QQ 3.2.33、3.2.34 上测试了识别、接入和消息收发，并在 Linux QQ 3.2.36（测试版）上完整测试。
- **Docker**：x86-64 和 ARM64 镜像都测试了构建、扫码登录、自动登录、重启和停止，以及容器内的动作；也测试了限制 CPU（x86-64 0.1 个核心、ARM64 0.2 个）时的接入。一行安装（`install-docker.sh`）在 x86-64 和 ARM64 服务器上测试了全新安装、扫码登录、AstrBot 接入、QQ 管理命令和大模型对话。
- **稳定性**：没有做过长时间连续运行的专门测试。
- 不支持的消息类型、未测试的场景等细节见 [已知限制](docs/KNOWN_LIMITS.md)。

## 常见问题

| 现象 | 处理 |
|---|---|
| 提示“找不到 Node.js” | 下载带 Node 的包，或者安装 Node.js 24（x64），或者把 `node.exe` 放进 NeroNet 文件夹 |
| 提示“还没有 QQ 在运行” | 登录机器人 QQ 即可，NeroNet 会自动接入，不需要重新启动 |
| 提示“QQ 以管理员身份运行” | 以普通方式重新启动 QQ，或右键 `start.bat` 选择“以管理员身份运行” |
| 提示“读取 QQ 进程信息被拒绝” | 把 NeroNet 文件夹加入安全软件（火绒、360 等）的信任列表，或暂时关闭进程防护 |
| 提示“QQ 还没有启动完成” | QQ 出现登录界面或主界面后，NeroNet 会自动接入 |
| 提示“有多个 QQ 在运行，请选择机器人账号” | 在管理界面「QQ 账号与连接」中点「设为机器人」，见上面的“电脑上有多个 QQ” |
| 提示“登录的不是机器人账号” | NeroNet 只接入记住的机器人账号。请在 QQ 里登录机器人账号；要换机器人账号，请使用新的数据目录 |
| 提示“NeroNet 已经在运行” | 已经在后台运行了，直接打开管理界面即可；要重启，先运行 `stop.bat` |
| 状态一直是“等待 QQ 完成登录” | 在 QQ 窗口里完成登录；NeroNet 会在登录后自动就绪 |
| 第一次启动时显示“正在识别当前 QQ” | 遇到新的 QQ 版本时会先识别，通常几秒，最长几分钟，等它完成即可 |
| 接入 QQ 失败 | 启动窗口和状态页 `http://127.0.0.1:5100/status` 会显示原因、错误编号和处理办法。处理后再运行一次 `start.bat` 即可重新接入，见 [部署说明第 2 节](docs/DEPLOY.md) |
| 提示“这个 QQ 里还留着另一个版本或另一个文件夹里的 NeroNet 组件” | 换了 NeroNet 版本后没有退出过 QQ。正常退出机器人 QQ 再重新登录，NeroNet 会自动接入，不需要重新启动 NeroNet |
| 管理界面和 OneBot 服务断开了几秒到十几秒，然后自己恢复 | NeroNet 与 QQ 之间的连接中断后会自动恢复。中断时正在发送的消息不会自动重发，见 [部署说明第 2 节](docs/DEPLOY.md) |
| 需要提交 issue | 在管理界面「健康报告」里点“导出诊断包”；管理界面打不开时双击 `diagnostics.bat`。诊断包生成在本机（NeroNet 文件夹里），令牌、密码和消息内容已去掉，QQ 号已替换，检查后附在 issue 里 |
| 忘记管理界面密码 | 停止 NeroNet，删除 `data\config\webui.json` 后重新启动，会生成新的初始密码（写在 `data\webui-initial-password.txt`） |
| 客户端调用动作返回 `retcode 1404` | 看返回的 wording：`NERONET_ACTION_DISABLED` 表示动作没有开放，在管理界面「动作权限」中勾选对应的档案或动作（或者编辑 `data\config\neronet-actions.json`），然后重启 NeroNet；`NERONET_ACTION_NOT_SUPPORTED` 表示 NeroNet 还没有实现这个动作，见 [已知限制第 3 节](docs/KNOWN_LIMITS.md)。调用 `get_supported_actions` 可以查看当前可用的动作 |

## 更新

把新版本的 zip 拖到 NeroNet 文件夹里的 `upgrade.bat` 上。它会校验新包、停止 NeroNet、换上新版本的程序文件并启动；`data` 不动，旧版本的文件保存在 `data\upgrade\` 里，新版本启动失败时自动换回。提示“这个 QQ 里还留着另一个版本或另一个文件夹里的 NeroNet 组件”时，正常退出机器人 QQ 再重新登录即可。回退和手动更新的方法见 [部署说明](docs/DEPLOY.md) 第 5 节。

从 2.1.x 升级到 2.2：2.1.x 的文件夹里还没有 `upgrade.bat`，这一次请用手动更新（停止旧版本，把新版本解压到新文件夹，把旧文件夹的 `data` 整个复制过去，启动新版本，再按提示退出并重新登录机器人 QQ）。之后的版本都可以用 `upgrade.bat` 或在管理界面更新。

## 文档

| 文档 | 内容 |
|---|---|
| [部署说明](docs/DEPLOY.md) | 启动和停止、多个 QQ、数据目录、更新和回退、环境变量、ffmpeg、固定目录部署 |
| [已知限制](docs/KNOWN_LIMITS.md) | QQ 版本、测试范围、没有实现的功能、运行时的表现 |
| [手机部署](docs/PHONE.md) | 只用手机在 Linux 云服务器上部署和管理 |
| [PRoot 教程](docs/PROOT.md) | 在安卓手机的 Termux（PRoot）里运行 |
| [AstrBot 接入](integrations/astrbot/README.md) | 同机、跨机器、Docker，测试过的插件 |
| [qq-bridge 接入](integrations/qq-bridge/README.md) | 适配器、DSH Web 和桌面客户端、与 AstrBot 共存 |
| [使用须知](EULA.md)、[数据说明](PRIVACY.md) | 首次登录管理界面时需要确认 |
| Linux 包内的 `README.md`、`docs/`；`NeroNet-2.3.0-docker.zip` 内的 `README.md` | Linux（x64 / ARM64）和 Docker 的安装、运行、部署和已知限制 |

## 目录

| 路径 | 内容 |
|---|---|
| `start.bat`、`stop.bat` | 启动、停止 |
| `upgrade.bat` | 原地升级：把新版本的 zip 拖到它上面（数据不动） |
| `diagnostics.bat` | 导出诊断包（提交 issue 时用） |
| `node.exe` | Node.js 运行时（只在带 Node 的下载包里有） |
| `app\` | 应用程序（单文件） |
| `webui\` | 管理界面 |
| `native\` | 在 QQ 进程内工作的组件（编译产物）及其校验清单 |
| `integrations\` | AstrBot、qq-bridge 的接入说明和工具 |
| `docs\` | 部署说明、已知限制、部署配置示例 |
| `scripts\` | 校验、安装、导出诊断包的 PowerShell 脚本；2.x 的启动和停止脚本（转到 `start.bat`、`stop.bat` 同样的命令，3.0 删除） |
| `data\` | 运行后生成：配置、消息库、日志（识别 QQ 的结果另存于 `%LOCALAPPDATA%\NeroNet\binding-cache`） |
| `LICENSE`、`LICENSE.zh-CN.md` | 许可协议（英文版和中文版） |
| `THIRD_PARTY_NOTICES.md` | 第三方组件的许可 |
| `SHA256SUMS.txt` | 包内全部文件的 SHA-256 |

## 安全提示

- 管理界面默认只监听 `127.0.0.1`，不要把它直接暴露到公网。
- 每个 OneBot 服务都应设置访问令牌。拿到令牌的程序可以用机器人账号收发消息。
- NeroNet 不保存 QQ 密码，也没有遥测。`data` 目录里有消息库、媒体缓存和令牌，请按敏感数据保管。
- NeroNet 不是腾讯的产品，与腾讯没有关联。用非官方方式接入 QQ 可能违反 QQ 的服务条款，并可能导致账号受限，请自行评估并承担风险。

## 许可

2.2.2 起，NeroNet 按 **NeroNet 许可协议** 提供，全文见 [LICENSE.zh-CN.md](LICENSE.zh-CN.md)（中文）和 [LICENSE](LICENSE)（英文），两者不一致时以中文版为准。2.2.1 及以前的版本仍按 PolyForm Noncommercial License 1.0.0。本协议不是开源许可，公开源代码和发行包只是为了透明、学习和非商业的自行部署。

- 只能用于**非商业用途**。个人、学习、研究和兴趣项目，以及学校、公益组织等都属于非商业用途。
- 可以修改，可以为自己或本组织内部构建安装包或容器镜像并部署到自己的设备上，可以向本仓库提交贡献，可以附带许可协议原样再分发完整的官方发行包。
- **满足条件可以发布非官方的非商业版本**（修改版或容器镜像、整合包等）：不收费；显著标明“非官方”并附上本仓库链接；Native 组件原样取自官方发行包；不把官方 Logo 和角色形象用于发行版自身、不冒充官方；不捆绑 QQ 安装包；附带许可协议全文并保留声明。不满足的需要先取得书面授权。
- `native\` 中的 Native 组件是专有组件：只能随完整的官方发行包安装运行，不得单独分发、修改或用于其他项目，不得反编译或逆向工程。发现安全问题请通过本仓库的私密安全报告告诉我们。
- 可以描述性地提及 NeroNet，例如“适用于 NeroNet 的……（非官方）”；未经授权不得使用官方 Logo 和角色形象，不得把 NeroNet 用作自己产品的主名称，也不得暗示与项目组有关。
- 商业用途（出售或转售、付费托管或代部署、并入付费产品、收费对外提供服务等）须事先取得书面授权。申请授权请在本仓库提交 Issue；涉及安全的问题请用私密安全报告。

第三方组件按各自的许可提供，见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。`integrations\qq-bridge\adapter\` 中包含修改过的 qq-bridge 文件，受其上游许可（PolyForm Noncommercial 1.0.0）约束，详见该目录的 `LICENSE`。
