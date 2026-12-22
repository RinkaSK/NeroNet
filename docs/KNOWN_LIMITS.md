# NeroNet 已知限制

适用版本：2.3.3（Windows 版）。Linux（x64 / ARM64）和 Docker 的差别见第 8 节，完整说明在 Linux 包的 `docs/KNOWN_LIMITS.md`。

## 1. 系统和 QQ 版本

- 需要 Windows 10 或 Windows 11（64 位）和 Windows x64 版 QQ。
- NeroNet 不限定 QQ 版本。遇到没见过的 QQ 版本时，第一次接入前先识别（通常几秒，最长几分钟），结果保存后直接使用。识别成功表示这个版本可以接入，不表示这个版本上的每项功能都单独测试过。
- 识别规则在 QQ 9.9.25 及以后的版本上核对过。更早的 QQ 可能识别不了，请先更新 QQ。
- QQ 以后的版本改动内部结构时可能识别不了。这时 NeroNet 显示原因和错误编号，不接入；可以先更新 NeroNet 再试，或提交 issue 并附上启动窗口的内容。
- 识别结果保存在当前 Windows 用户的 `%LOCALAPPDATA%\NeroNet\binding-cache`，换电脑或换 Windows 用户后会重新识别一次。

## 2. 测试范围

- 2.3.3 在 Windows（QQ 9.9.37、9.9.38）、Linux x64 Docker（Ubuntu 24.04，Linux QQ 3.2.36-55173）和 ARM64 PRoot（Linux QQ 3.2.36-55173）上完成了全部动作和媒体收发测试。2.3.2 还在 Debian 12 上测试了 Docker 一行安装的更新、卸载后重装和已有其他 AstrBot 的情况。2.3.1 还在 Debian 12 和 AlmaLinux 8 的 Docker 上完成了同样的测试，并在 Rocky Linux 9、AlmaLinux 9 上安装到显示登录二维码。
- 更新方式测试了 Windows 用 `upgrade.bat`、Linux 用 `upgrade.sh`（ARM64 PRoot）从 2.3.2 原地升级，以及 Docker 用安装脚本更新。
- PRoot 只在 ARM64 Linux 上的 PRoot 和安卓 14 模拟器（含从 2.2.1 升级）上测试过，没有在真实手机上测试。
- 没有做长时间连续运行测试。测试在有限的群和账号中进行，不能代表所有群和所有消息类型。

## 3. 没有实现的功能

- 没有实现的动作返回 `retcode 1404`（wording 为 `NERONET_ACTION_NOT_SUPPORTED`），写进动作配置的 `extraActions` 也一样。当前可用的动作可以用 `get_supported_actions` 查询。
- QQ 空间相册的管理、QQ 频道没有对应的动作。
- 不能作为消息段发送：`markdown`、`poke`、`contact`、`share`、`location`、收到的 `flash_file`，返回 `retcode 1400`（`NERONET_SEGMENT_UNSUPPORTED`）。戳一戳请用 `send_poke`、`group_poke`、`friend_poke`。
- 不支持对所有账号生效的全局配置文件 `onebot.json`。

## 4. 有条件或行为特别的功能

权限：

- 作用于其他人、无法撤销或交出网页登录凭据的 7 组动作需要手动开启，见 [DEPLOY.md](DEPLOY.md) 第 8 节「动作权限」；没有开启时返回 `retcode 1404`（`NERONET_ACTION_DISABLED`）。解散群单独在 `group-dismiss` 里，开启 `group-admin` 不包括解散群。
- `web-credentials` 交出的 Cookie 等同于机器人账号的网页登录态，只对信任的客户端开启。
- 撤回（`delete_msg`）默认开放：机器人是群管理员时，客户端也能撤回其他成员的消息。
- 状态命令 `#状态` 默认开启，任何群和私聊里的任何人都能触发，回复里有版本号和平台；可以在「OneBot 配置」中关闭。

发送：

- 单个请求（HTTP 请求体或一条 WebSocket 消息）最大 64 MiB，超过时返回 `retcode 1400`（`NERONET_REQUEST_TOO_LARGE`），连接保持；超过 128 MiB 的 WebSocket 消息不读取并断开连接。更大的媒体请用 URL、路径或 `upload_file_stream`。
- 一条消息的文字超过约 15000 字节（约 5000 个汉字）时，按顺序拆成几条发送，优先在换行处断开，其次在句末或空格处；引用留在第一条，返回最后一条的 `message_id`。最多拆成 10 条（约 150000 字节、5 万个汉字），超过时不发送，返回 `NERONET_REQUEST_TOO_LARGE`，请改发文件或合并转发。
- 合并转发不拆分，内容太大时 QQ 会拒绝（`NERONET_FORWARD_FAILED`，代码 193）。实测 80 个节点、每个 300 字可以发送，100 个节点、每个 300 字被拒绝；更多内容请分成几个转发。
- @ 的号码不在群里时按文字发送（不提醒），引用的消息 NeroNet 没有存过时去掉引用，其余内容照常发送，改动列在结果的 `degraded` 里。需要整条失败时开启“严格模式”（`messages.strictSegments`）。
- 一条消息里有视频或音乐卡片和其他内容时，按顺序拆成几条发送（每个视频、每张音乐卡片单独一条），返回最后一条的 `message_id`。
- 临时会话（群成员不加好友发起的私聊）：收到的消息上报为 `sub_type` 为 `group` 的私聊消息，`sender.group_id` 是来源群。只能回复最近 7 天内发来过临时消息的成员：用 `send_private_msg` 带 `group_id` 指定来源群，不带时使用对方最近一次的临时会话。对方是好友时一律按好友私聊发送。临时会话不能发送文件、合并转发和音乐卡片。
- `music` 需要设置签名服务 `musicSignUrl`，否则返回 `retcode 1400`（`NERONET_MUSIC_SIGN_REQUIRED`）。`dice`、`rps` 的点数和手势由 QQ 决定，指定的结果不起作用。收到的商城表情上报为 `mface`，可以原样再发送。
- 合并转发最多嵌套 3 层。节点里只能有文字、表情、图片、视频、文件、@、JSON 和 XML 卡片、嵌套的合并转发；不能有引用、语音和戳一戳。文件只能放在群聊的合并转发里，会先发到这个群（之后留在群文件里），需要允许 `upload_group_file`。节点里的视频和文件各自拆成同一发送者的单独一条。只上传不发送（`upload_forward_msg` 不给目标）时不能有图片和视频。引用已有消息的节点只能引用 NeroNet 收到或发出过的消息。
- 表情回应（`set_msg_emoji_like`、`get_msg_emoji_likes` 等）只能用于群消息，用于私聊消息时返回 `retcode 1400`（`NERONET_REACTION_GROUP_ONLY`）。
- `send_custom_face` 只能发送机器人账号收藏里已有的表情。
- `send_qzone_msg` 不传 `ugc_right` 时所有人可见。
- `upload_image_to_qun_album` 上传中断时不自动重传；`del_group_album_media` 只在相册前 50 页里查找。

- 用 `file_id` 把文件发到另一个会话时，先下载再重新上传；取不到下载地址时返回 `NERONET_FILE_COPY_FAILED`。
- 发送群文件返回的 `message_id` 取自 QQ 推回的消息；3 秒内没有收到时返回的编号不能用于撤回和引用。

读取：

- 语音转文字（`fetch_ptt_text`）、单条消息转发（`forward_friend_single_msg`、`forward_group_single_msg`）、按 `message_id` 标记已读只能用于 NeroNet 消息库里有的消息。`_mark_all_as_read` 标记机器人所在的全部群和消息库里最近的 500 个私聊。
- `get_group_msg_history`、`get_friend_msg_history` 用 `message_id` 或 `message_seq`（QQ 消息序号，取自消息里的 `message_seq`）指定起点，两者都给时以 `message_id` 为准，`message_seq` 不是有效序号时返回错误；结果包含起点那条，一次最多 200 条。`reverse_order` 也可写作 `reverseOrder`。
- `get_group_msg_history` 取起点之后的消息（`reverse_order` 为 false）时需要同时给起点，只从 QQ 服务器读取，失败时返回错误。
- `get_image` 拿不到图片内容时（超过 8 MiB、地址不在 QQ 图片服务器范围内、下载失败）返回图片地址，原因写在 `content_error` 里。
- `get_record` 转成 wav 以外的格式需要 ffmpeg，没有时返回 `NERONET_RECORD_CONVERTER_MISSING`。
- `download_file` 只接受 http(s) 地址或 base64 内容，不复制本机文件，不支持自定义请求头；单个文件最大 100 MiB，超过一天自动删除。
- 按地址下载文件（消息里的媒体、`download_file`）时不访问本机和内网地址；已连接的 OneBot 客户端所在主机的内网地址除外（本机和网关地址仍不访问）。代理软件把域名解析到 `198.18.0.0/15`（fake-ip）时照常下载。启动前设置 `NERONET_ALLOW_PRIVATE_DOWNLOADS=1` 后不再限制。
- `get_friend_list` 只返回真实好友，不含“我的设备”。
- `get_online_clients` 返回本次运行中 QQ 最近一次推送的在线设备列表，还没收到推送时为空。

- `get_group_msg_history` 不带起点时从 QQ 报告的最新消息开始；读不到时从消息库里最新的一条开始。

事件：

- 群消息里的 `sender.role`、`title` 取自群成员列表。每个群在每次启动后的第一条消息最多等待 1.5 秒读取列表，之后不再等待；列表里没有发送者时 `role` 为 `member`。
- 离线期间的消息默认不补推。开启“离线消息补推”（`messages.backfill`）后，恢复在线时补推最近 50 个群和 20 个私聊中 NeroNet 存过之后的消息，每个会话最多 100 条、最长 1440 分钟；补推的事件带 `neronet_backfill: true`，其中的状态命令不执行，管理命令不执行也不推送。
- `bot_status` 只在连接断开和恢复时推送，第一次连接不推送；当前状态可以用 `get_status` 读取。
- 群名片变更 `group_card`：QQ 不单独通知名片变更，NeroNet 在成员下一次发言时发现并推送（新旧名片都有）；成员不发言就不推送，本次运行中第一次见到这个成员之前的变更不推送。
- 好友申请附带的验证语由 QQ 作为一条临时会话消息另外送达，接入的框架会把它当作普通私聊处理。
- 机器人离线期间收到的加群申请不推送事件，可以用 `get_group_system_msg` 查到并用其中的 `flag` 审批。
- 多个客户端同时连接时，每个客户端都会收到同一条消息，需要自己避免重复回复。

## 5. 运行时的表现

- **接入失败**：NeroNet 不退出，启动窗口和状态页 `http://127.0.0.1:5100/status` 显示原因、错误编号和处理办法。QQ 没准备好时一直等待；没有在 QQ 里留下影响的失败自动再试（15 秒、60 秒，之后每次加倍，最长 5 分钟）；再运行一次 `start.bat` 立即再试。
- **识别失败的记录**：同一个 QQ 程序文件用同一套规则识别失败时结果会被记住，下次启动直接显示原因，不重新扫描；超时、文件读取错误等临时原因不记。再运行一次 `start.bat` 或更换 NeroNet 版本会重新识别。
- **接入结果不能确认**：NeroNet 停止使用这个 QQ 进程，直到它退出。需要在 QQ 主菜单里“退出”并重新登录机器人 QQ（只关闭窗口或退出账号不够），不需要删除文件。
- **连接中断**：自动重新接入，不限次数，等待依次为 2 秒、5 秒、15 秒、60 秒，之后每 5 分钟一次。Windows 版不重启 QQ。恢复期间管理界面和 OneBot 服务不可用，中断时正在发送的消息不自动重发。
- **断网**：发送默认立即返回 `NERONET_ACCOUNT_OR_NETWORK_UNAVAILABLE`；开启“断线时的发送”后先等待恢复（5～300 秒，最多 32 个请求）。网络恢复后自动回到在线，不补发。
- **账号被 QQ 服务器下线**（例如登录失效）：QQ 的自动登录通常也会失效，需要有人在 QQ 里重新登录，登录后自动接回。可以用 `http://127.0.0.1:5100` 的 `waitingForLogin`、`waitingSince`、`wasReadyBefore` 发现这种情况。
- **停止**：还在等待图片等媒体的消息最多再等 2 秒，未完成的存进消息库、记为未推送，只在开启“离线消息补推”时于下次启动后补推。
- **组件**：NeroNet 停止后，加载进 QQ 的组件留到 QQ 退出为止。更换 NeroNet 版本或移动文件夹后，需要退出并重新登录机器人 QQ。

## 6. 部署

- 多个 QQ 时按账号接入机器人 QQ；还没有记住机器人账号时，在管理界面「QQ 账号与连接」中选择，设置后不能更改。识别不出账号时（QQ 以管理员身份运行、读取被安全软件拦截）用 `-BotPid`、`-AdminPid` 指定。
- 更新：`upgrade.bat` 原地升级，或在管理界面「关于与版本」里更新。程序目录不能写入或关闭了“每天自动检查”时不能在管理界面更新。从 2.2.x 升级见 [DEPLOY.md](DEPLOY.md) 第 5 节。
- 发行包的 `SHA256SUMS.txt` 有发布者签名（`SHA256SUMS.txt.minisig`），`upgrade.bat` 和管理界面更新自动核对；从解压后的文件夹升级或回退时无法核对签名。`scripts\Test-NeroNet.ps1` 只证明文件完整。程序文件没有代码签名，安全软件可能提示。
- 从浏览器下载的 zip 解压后，运行 `start.bat` 时 Windows 可能提示“无法验证发布者”；解压前在 zip 的“属性”里勾选“解除锁定”可以避免。
- 不要把 NeroNet 放在 OneDrive、网盘同步目录等会锁定文件的位置：配置文件被占用时管理界面可能暂时无法启动。
- 部署配置和动作配置只在启动时读取，修改后需要重启 NeroNet。动作配置有错误时跳过出错的部分并在日志里警告。
- 第一次生成配置时，默认端口（管理界面 5099、OneBot HTTP 3000、WebSocket 3001）被其他程序占用时改用之后的空闲端口；已有的配置不改。之后某个 OneBot 服务的端口被占用时，只有这个服务不可用，NeroNet 定时重试，管理界面显示原因。
- 不用部署配置、程序文件夹不能写入且还没有数据时，数据目录放在 `%LOCALAPPDATA%\NeroNet`，启动时提示；诊断和接入脚本自动找到它。
- 包内说明文档（`docs\`、`*.md`、`*.txt`、许可证文本）被修改不影响启动；程序文件必须与 `SHA256SUMS.txt` 一致。
- 管理界面默认只允许本机访问，登录认证不能关闭。
- 包内不含 QQ 和 ffmpeg；Node.js 只在带 Node 的下载包里附带。
- 运行记录 `gateway-metadata.jsonl`、`supervisor-metadata.jsonl` 各自最多保留约 24 MiB。

## 7. 接入的客户端

- **AstrBot**：不保证插件市场里的每个插件都兼容。自己读取 Cookie 再访问 QQ 空间的插件需要开启 `web-credentials`，没有测试过。见 [integrations/astrbot/README.md](../integrations/astrbot/README.md) 第 10 节。
- **qq-bridge**：第三方项目，作者已停止维护，只能用于非商业用途。NeroNet 只适配 `v0.2.2-rc1`。见 [integrations/qq-bridge/README.md](../integrations/qq-bridge/README.md)。

## 8. Linux 和 Docker

与 Windows 版不同或需要注意的地方（详见 Linux 包的 `docs/KNOWN_LIMITS.md`）：

- 支持 x64 和 ARM64，需要 glibc 2.35 或更新，不支持 32 位系统。包、QQ 和 Node.js 的架构必须一致。QQ 需要用官方 deb 安装。
- 组件在 QQ 启动时加载：NeroNet 需要自己启动 QQ，或把已在运行的 QQ 重启一次，不能在不重启的情况下接入。不是 NeroNet 启动的 QQ，没有桌面时自动重启，在桌面会话里默认只提示退出。
- QQ 需要图形显示（桌面或 Xvfb）。没有桌面时用管理界面「运行总览 → 扫码登录」或 `login-qr` 扫码登录。
- 一个 Linux 用户只管理一个机器人 QQ，没有 `-BotPid`、`-AdminPid`；多个机器人请用不同的 Linux 用户。用 sudo 运行脚本时自动改以数据目录所属的用户运行（还没有数据时是运行 sudo 的用户）。
- 不提供现成的 Docker 镜像，安装脚本或构建文件在本机构建，需要官方 Linux QQ 安装包。安装脚本用于已装 Docker 的 Linux，或用 apt、dnf、yum、zypper、apk 安装 Docker；默认端口被占用时改用空闲端口，结束时显示实际地址。Docker 不能在管理界面更新。
- 同一个机器人账号同一时间只能在一处登录；在 Linux、Docker 和 Windows 之间切换时，另一处会被挤下线。
- PRoot（安卓 Termux）为实验性支持：纯血鸿蒙（HarmonyOS NEXT / 5）装不了 Termux，不支持；NeroNet 不能放在手机存储（`/sdcard`、`/storage`）里；虚拟显示（Xvfb）被系统结束后自动重新启动。
