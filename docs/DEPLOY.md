# NeroNet 部署与更新

适用版本：2.3.3（Windows 版）。示例中的路径和进程号请换成实际值。Linux（x64 / ARM64）和 Docker 的部署说明在各自的包和构建文件里。

## 1. 准备

- Windows x64。
- Node.js 24 或更新的版本（x64）。带 Node 的下载包（`-with-node`）已附带，不用另装；用的不是测试过的 24 版本时，启动时会提示一下。用不带 Node 的下载包时，安装 Node.js 后 `node` 在 PATH 中即可；也可以把 `node.exe` 放进 NeroNet 文件夹，或用 `-NodePath` 指定。NeroNet 优先使用文件夹里的 `node.exe`。
- 已安装的 Windows 版 QQ，版本在 [KNOWN_LIMITS.md](KNOWN_LIMITS.md) 第 1 条列出的范围内。
- 机器人的 QQ 账号，在 NeroNet 启动前或启动后登录都可以。电脑上只运行这一个 QQ 即可（例如云服务器）。

## 2. 直接使用

1. 把压缩包解压到一个文件夹。
2. 双击 `start.bat`，并登录机器人 QQ。这两步的顺序不限：QQ 先登录、NeroNet 后启动也可以。

启动时 NeroNet 依次做这些事：

- 查找正在运行的 QQ，并识别每个 QQ 登录的账号。还没有 QQ、QQ 还没登录完成，或者有多个 QQ 时，NeroNet 照常启动，管理界面可以直接使用，机器人 QQ 登录或选定后自动接入（多个 QQ 见第 3 节）。
- 在 `data` 目录里写好运行配置 `data\deployment.json`（每次启动都会按当前位置和 QQ 路径刷新；运行中改用另一个位置的 QQ 时也会自动更新，不需要重新启动 NeroNet）。
- 核对包内文件与 `SHA256SUMS.txt` 一致、Native 组件与 `native\native-manifest.json` 一致。说明文档（`docs\`、`*.md`、`*.txt`、许可证文本）的改动只记录，不影响启动。

启动后窗口里显示：

```
NeroNet 已启动。状态：已就绪
  机器人 QQ 进程：1234（电脑上唯一运行的 QQ）
  管理界面：http://127.0.0.1:5099
  初始密码：C:\Users\<用户名>\NeroNet\data\webui-initial-password.txt（首次登录后请修改，修改后这个文件会自动删除）
  数据目录：C:\Users\<用户名>\NeroNet\data
  停止：运行 stop.bat
```

- 状态不是“已就绪”时（例如 QQ 还没登录完），NeroNet 在后台继续等待，窗口可以关掉。
- “管理界面”一行是管理界面实际监听的地址。第一次启动时 5099 被其他程序占用会改用之后的空闲端口；之后端口被占用时，这一行改为说明端口被占用：在 `data\config\runtime.json` 里把 `webuiPort` 改成其他端口（或启动前设置环境变量 `NERONET_WEBUI_PORT`），再重新启动。
- `http://127.0.0.1:5100` 返回就绪状态（JSON，可用于脚本检查）：就绪时 HTTP 200，没有就绪时 HTTP 503，并给出 `state`、`reason`；`waitingForLogin` 为 true 表示 QQ 在等登录，`waitingSince` 是开始等待的时间，`wasReadyBefore` 表示这次运行之前接入过。接入过、又等登录好几分钟，通常是 QQ 让账号下线后自动登录失效了，需要有人在 QQ 里重新登录。`/status` 在浏览器里是状态页，请求头带 `Accept: application/json` 或加 `?format=json` 时返回同样的 JSON。
- 第一次打开管理界面：用初始密码登录，确认使用须知和数据说明，然后按页面要求设置新密码，再用新密码登录。设置后 `webui-initial-password.txt` 会自动删除，启动时也不再提示初始密码；如果文件没能删除，界面会提示手动删除它。以后修改密码在「安全与访问」里。
- 首次启动会自动建好两个只监听本机的 OneBot 服务：HTTP `127.0.0.1:3000` 和正向 WebSocket `127.0.0.1:3001`（端口被其他程序占用时改用之后的空闲端口），端口和访问令牌在管理界面「OneBot 配置」里查看。

停止：双击 `stop.bat`。它请求正常关闭并等待最多 40 秒，不会强行结束进程。NeroNet 停止后，已经加载进 QQ 的组件会留在 QQ 进程里，直到 QQ 退出。

其他说明：

- 每次启动时，NeroNet 会把自己的程序文件夹和 `data` 文件夹设为只有当前用户、系统和管理员可以访问。程序直接放在盘符根目录或桌面、下载、文档等文件夹本身时，不改这些位置的权限，只限制其中的 `data` 文件夹。
- 启动需要有权限访问 QQ 进程。QQ 以管理员身份运行时，请右键 `start.bat` 选择“以管理员身份运行”。不需要关闭系统的安全防护。
- 机器人 QQ 退出后重新登录，NeroNet 会自动重新接入，不需要重启 NeroNet。NeroNet 在接入前识别 QQ 登录的账号：登录的不是 `data` 目录记住的机器人账号时，不接入这个 QQ，也不会向它加载任何组件，继续等待机器人账号登录。
- QQ 还没登录完成时识别不出账号。这时如果只有这一个 QQ，NeroNet 会先接入它，登录后再核对账号；账号不符时放开它，已加载的组件会留在那个 QQ 进程里，直到它退出。
- 想换一个机器人账号：停止 NeroNet，换一个新的 NeroNet 文件夹（或清空 `data` 目录）再启动。

连接中断后的自动恢复：

- NeroNet 与 QQ 里的组件之间的连接意外中断时，NeroNet 会自动恢复：先确认旧的连接已经清理干净，再重新核对 QQ 进程、账号和登录状态，然后重新接入。正常情况下几秒到十几秒完成。
- 恢复期间管理界面和 OneBot 服务不可用，恢复后自动可用，客户端按自己的重连方式重新连接即可。
- **中断时正在发送的消息不会自动重发。** 这些请求会收到失败的回应，但消息有可能已经送达，是否重发由客户端自己决定。
- 自动恢复不限次数，每次之前的等待依次是 2 秒、5 秒、15 秒、60 秒，之后每 5 分钟一次，每次都记录在 `supervisor-metadata.jsonl` 里（`reattachScheduled`）。成功接入后重新从 2 秒开始。Windows 版 NeroNet 不会重启 QQ。
- 无法确认旧的连接已经清理干净时，NeroNet 不再使用这个 QQ 进程（记录为 `recoveryBlocked`），但会继续运行：正常退出并重新登录机器人 QQ 后自动接入新的进程。
- 用 `stop.bat` 停止的 NeroNet 不会自动恢复；恢复过程中运行 `stop.bat` 也会立即停止。
- 恢复时如果登录的不是绑定的机器人账号，或者 QQ 还没登录完，NeroNet 按第 2、3 节的规则保持等待。

接入 QQ 失败时：

- 启动窗口会显示这次失败的原因、错误编号、QQ 的版本和处理建议；会自动再试的失败还会显示多久后再试。组件没有给出具体原因时，窗口会如实写“原因尚未确认”。再试后仍是同样的失败时，窗口只补充有变化的内容，例如下次再试的时间。
- 没有在 QQ 里留下影响的失败会自动再试，间隔依次是 15 秒、60 秒，之后每次加倍，最长 5 分钟。处理问题后再运行一次 `start.bat`，会立即再试一次。
- 同一个 QQ 程序文件用同一套规则识别失败时（例如 QQ 的内部结构变了），结果会被记住，之后的启动直接显示这个原因，不再花时间重新扫描，窗口里会写明。超时、文件读取错误这类临时原因不会被记住。再运行一次 `start.bat` 会清除记录，下次重新识别；换 NeroNet 版本后也会重新识别。
- 一次接入的结果不能确认时（例如组件没有确认已经清理完成），NeroNet 会对这个 QQ 进程启用保护，在它退出之前不再接入。保护记录是 `data` 目录里的 `native-startup-unresolved.json`，其中也保存了当时的原因。
- 解除保护的方法是正常退出这个 QQ 进程：在 QQ 主菜单里选“退出”，只关闭窗口或只退出账号时进程可能还在。QQ 进程退出后保护自动解除，不需要手动删除文件。如果失败的原因没有处理，重新登录后会再次得到同样的结果。
- `start.bat` 或 `stop.bat` 本身出错时，窗口会显示出错的脚本和行号，同样的内容也会追加到 `data\launcher-failure.log`。
- 反馈问题时，请提供启动窗口显示的内容，以及 `data\launcher-failure.log`（如果有）和 `data\supervisor-metadata.jsonl` 里这次启动的记录（同一次启动的记录带有相同的 `runId`）。不要发送密码、令牌、数据库和聊天内容。

## 3. 电脑上有多个 QQ

NeroNet 按账号选择机器人 QQ：

- 第一次接入后，`data` 目录会记住机器人账号（`data\account-binding.json`）。之后只接入这个账号登录的 QQ，其他账号的 QQ 一律不接入。
- 还没有记住机器人账号、又有多个已登录的 QQ 时，NeroNet 不会自己挑选，状态显示“请选择机器人账号”。打开管理界面的「QQ 账号与连接」，每个 QQ 都列出了登录的账号，在机器人账号那一行点「设为机器人」即可。设置后不能更改；要换机器人账号，请使用新的 NeroNet 文件夹或清空 `data` 目录。
- 管理界面的「QQ 账号与连接」也会列出其他 QQ 和它们的账号，并注明“不会接入”。

识别不出账号时（例如 QQ 以管理员身份运行，或安全软件拦截了读取），也可以在启动时用进程号指定：

- `start.bat -BotPid 1234`：指定机器人 QQ 的进程号。
- `start.bat -AdminPid 5678`：指定一个永远不接入的 QQ。

进程号可以在管理界面的「QQ 账号与连接」或任务管理器中查看。

## 4. 数据目录

直接使用时，数据目录是 NeroNet 文件夹里的 `data`。NeroNet 文件夹不能写入、还没有数据时，数据目录改为 `%LOCALAPPDATA%\NeroNet`，启动时提示；诊断和接入脚本自动找到它。

| 路径 | 内容 |
|---|---|
| `deployment.json` | 运行配置（自动生成） |
| `webui-initial-password.txt` | 管理界面的初始密码。修改之前重启不会改变。只在还没有修改密码时存在，修改密码后自动删除 |
| `config\runtime.json` | 管理界面的监听地址、端口和日志保留设置 |
| `config\local-token` | 默认的 OneBot 访问令牌（首次启动时生成，默认的两个服务使用它） |
| `config\onebot_<机器人QQ>.json` | OneBot 服务配置（含访问令牌） |
| `config\neronet-actions.json` | 动作配置（开放哪些动作） |
| `config\neronet.json` | 全局设置，改后重启生效：`localFileRoots`（允许发送本地文件的额外文件夹，绝对路径列表；默认只允许临时目录和 NeroNet 自己的媒体目录。映射网络盘上的文件夹写盘符路径，例如 `Z:\bot`；写成网络路径 `\\server\share` 的会被忽略，启动时在日志里警告）、`musicSignUrl`（音乐卡片的签名服务地址，见第 8 节）、`owners`（可以用 QQ 管理命令的管理员 QQ 号） |
| `config\webui.json` | 管理界面的密码哈希 |
| `data\upper\messages.sqlite` | 消息库。文件损坏时自动重建并保留能读出的消息，原文件改名为 `messages.sqlite.damaged-<时间>` |
| `data\neronet-images\` | 图片缓存 |
| `data\downloads\` | `download_file` 保存的文件，超过一天自动删除 |
| `logs\neronet-<日期>.log` | 日志 |
| `supervisor-metadata.jsonl`、`gateway-metadata.jsonl` | 启动和关闭记录，各自最多保留约 24 MiB |

备份时备份整个数据目录。其中有令牌和聊天内容，请按敏感数据保管。

数据目录之外，NeroNet 还会把识别 QQ 程序文件的结果保存在当前 Windows 用户的 `%LOCALAPPDATA%\NeroNet\binding-cache` 里（这个文件夹无法创建或写入时，改存到数据目录的 `binding-cache`）（不含账号和聊天数据）。删除它只会让下次接入时重新识别一次。

## 5. 更新和回退

NeroNet 每天检查一次 GitHub 上有没有新的正式版，有新版本时在管理界面顶部、「关于与版本」和启动窗口中提示。检查只读取版本号，不会自动下载或安装；可以在「关于与版本」中关闭，或设置环境变量 `NERONET_UPDATE_CHECK=0`。

**在管理界面更新**：有新版本时，「关于与版本」里会出现“下载”按钮。NeroNet 只从 GitHub 发布页下载本平台的包和 `SHA256SUMS.txt`，先用程序里内置的发布公钥验证签名（`SHA256SUMS.txt.minisig`），再核对包的哈希；都通过后，点“更新到 x.y.z”，再次输入管理密码（开启了两步验证时还要输入验证码），然后自动执行下面的原地升级。管理界面会断开一会儿，之后自动重新连接并显示结果。Docker、不能写入的程序目录不支持这种方式；关闭“每天自动检查”时这个功能也关闭。

从 2.2.x 升级：可以直接用旧文件夹里的 `upgrade.bat`（已测试 2.2.2）。升级失败时会自动恢复原版本，这时用新包里的 `upgrade.bat` 替换旧文件夹里的同名文件，再升级一次。

从 2.1.x 升级到 2.2：2.1.x 的文件夹里还没有 `upgrade.bat`，这一次请用手动更新（停止旧版本，把新版本解压到新文件夹，把旧文件夹的 `data` 整个复制过去，启动新版本，再按提示退出并重新登录机器人 QQ）。之后的版本都可以用 `upgrade.bat` 或在管理界面更新。

**原地升级**（推荐）：直接把新版本的 zip 拖到 NeroNet 文件夹里的 `upgrade.bat` 上（或运行 `upgrade.bat <zip 的路径>`），会自动核对发布签名；连不上 GitHub 时会询问是否继续（输入 继续 或 y）。`upgrade.bat` 会：

1. 核对发布签名，校验新包（文件清单和组件清单）。只接受比当前新的版本。
2. 正常停止 NeroNet。QQ 继续运行。
3. 把当前版本的程序文件移到 `data\upgrade\previous-<旧版本号>\`，再换上新版本的文件。`data` 里的配置、消息库和登录信息都不动，包里没有的文件也不动。
4. 启动新版本。新版本启动失败时，自动换回旧版本并重新启动。换回的只是程序文件，`data` 不会退回升级前的状态；2.3 没有改变 `data` 里文件的格式（新增的设置项旧版本会忽略），旧版本可以直接使用。

新版本的组件和 QQ 里已经加载的不同时，启动后会提示“这个 QQ 里还留着另一个版本或另一个文件夹里的 NeroNet 组件”。这时不需要停止 NeroNet：正常退出机器人 QQ 再重新登录，NeroNet 会自动接入。电脑上的其他 QQ 不需要退出。移动或改名 NeroNet 文件夹后也会出现同样的提示（组件是从原来的位置加载的），处理方法相同。

**回退**：运行 `upgrade.bat data\upgrade\previous-<旧版本号> --allow-downgrade`，或者用旧版本的 zip 加上 `--allow-downgrade`。从解压后的文件夹升级或回退时无法核对签名，只给出提示。消息库和图片引用不保证跨版本通用；需要完全回到更新前的状态时，先备份 `data`。

**手动更新**仍然可以：停止旧版本，退出并重新登录机器人 QQ，把新版本解压到新文件夹，把旧文件夹里的 `data` 整个复制过去，再启动新版本。不要把不同版本的文件混在一起使用（例如新的 `app` 配旧的 `native`）。

QQ 自身更新后，NeroNet 第一次接入新版本时会先识别（通常几秒，最长几分钟，启动窗口会显示“正在识别当前 QQ”），识别成功就照常接入。识别不了时会显示原因，这时 NeroNet 不会接入这个 QQ。用于正式服务的机器人，建议关闭 QQ 的自动更新，先在测试环境确认新版本可用再更新。

## 6. 环境变量

都在启动 NeroNet 之前设置，全部可选。

| 变量 | 作用 |
|---|---|
| `NERONET_FFMPEG` | `ffmpeg.exe` 的完整路径 |
| `NERONET_HIGHWAY_PROXY` | 上传图片、语音、视频时使用的 HTTP 代理 |
| `NERONET_LOG_LEVEL` | 日志级别 |
| `NERONET_WEBUI_BOOTSTRAP_PASSWORD` | 第一次启动时使用的管理界面密码（至少 8 个字符），代替随机初始密码。使用它时不会生成 `webui-initial-password.txt` |
| `NERONET_DEPLOYMENT_PROFILE` | 部署配置文件路径（第 9 节）；与 `-DeploymentProfile` 作用相同 |

## 7. 可选：ffmpeg

发送 WAV、SILK 语音和发送视频都不需要 ffmpeg。以下情况需要：

- 发送 MP3、OGG、AMR 等其他格式的音频。
- 生成视频封面（没有 ffmpeg 时使用默认封面，视频本身不受影响）。
- `get_record` 的 `out_format` 转码：转成 wav 不需要；转成 mp3、amr、wma、m4a、spx、ogg、flac 需要，并且 ffmpeg 要带有相应的编码器。

最简单的办法：在管理界面「系统配置 → 数据与格式」里点“下载并安装 ffmpeg”。NeroNet 从自己的 GitHub 发布页下载 ffmpeg 的 LGPL 版本（约 55 MB），校验发布签名和文件后放在 `<数据目录>\data\tools\ffmpeg` 里，之后自动使用。也可以自己把 `ffmpeg.exe` 放在 PATH 中，或设置 `NERONET_FFMPEG`（设置后只用它）。没有 ffmpeg 时，需要它的调用返回 `NERONET_RECORD_CONVERTER_MISSING` 之类的明确错误，不会返回伪造的结果。

## 8. 接入 OneBot 客户端

- AstrBot：见 [integrations/astrbot/README.md](../integrations/astrbot/README.md)。
- qq-bridge：见 [integrations/qq-bridge/README.md](../integrations/qq-bridge/README.md)。
- 其他客户端：在管理界面「OneBot 配置」中添加 HTTP 或 WebSocket 服务并设置令牌即可。

### 动作权限

2.1 起，NeroNet 实现的动作默认全部开放，客户端接入后不需要再开放动作。只有下面 7 组需要手动开启：

| 档案 | 包含的动作 | 说明 |
|---|---|---|
| `group-admin`（群管理） | `set_group_kick`、`set_group_kick_members`、`set_group_ban`、`set_group_whole_ban`、`set_group_admin`、`set_group_card`、`set_group_name`、`set_group_special_title`、`set_group_leave`（退群）；群设置 `set_group_add_option`、`set_group_search`、`set_group_new_member_history_visibility`、`set_group_member_permissions`、群头像 `set_group_portrait` | 作用于真实成员，踢人和退群无法撤销；群头像和群设置可以改回。不含解散群 |
| `group-dismiss`（解散群，2.3） | `set_group_leave` 带 `is_dismiss: true`：机器人是群主时解散群；同时允许退群 | 群被删除，无法恢复。只开启 `group-admin` 时带 `is_dismiss` 返回 `retcode 1404` |
| `group-files`（群文件管理） | `create_group_file_folder`、`delete_group_file`、`delete_group_file_folder`、`delete_group_folder`、`rename_group_file`、`rename_group_file_folder`、`move_group_file`、`trans_group_file`、群相册删除 `del_group_album_media`（2.3） | 包括其他成员上传的文件，删除后无法恢复 |
| `requests`（好友与申请） | `set_friend_add_request`、`set_group_add_request`、`get_group_system_msg`、`get_group_ignore_add_request`、`get_doubt_friends_add_request`、`set_doubt_friends_add_request`、`delete_friend` | 申请事件总是推送；读取申请列表、处理申请和删除好友需要开启 |
| `group-notice`（群公告与待办） | `_send_group_notice`、`_del_group_notice`、`set_group_todo`、`complete_group_todo`、`cancel_group_todo` | 读取群公告（`_get_group_notice`）和群待办列表默认开放 |
| `web-credentials`（网页登录凭据） | `get_cookies`、`get_csrf_token`、`get_credentials` | 拿到的凭据等同于机器人账号的网页登录态，只对信任的客户端开启 |
| `qzone-admin`（QQ 空间管理，2.3） | `set_qzone_ban` | 空间黑名单作用于其他人。删除本账号的说说（`delete_qzone_msg`）默认开放 |

撤回（`delete_msg`）默认开放：机器人是群管理员时，客户端也能撤回其他成员的消息。状态命令 `#状态` 默认开启，任何群和私聊里的任何人都能触发，回复里有版本号和平台；不需要时在管理界面「OneBot 配置」的状态命令里关闭。

开启方法：在管理界面「管理 → 动作权限」中勾选，保存后重启 NeroNet 生效；开启群管理、解散群、群文件管理、好友与加群申请、网页登录凭据、QQ 空间管理时会要求再确认一次。也可以编辑数据目录的 `config\neronet-actions.json`：

```json
{"profiles":["group-admin","requests"]}
```

只需要某一组里的个别动作时，写在 `extraActions` 里，例如 `{"extraActions":["set_group_ban"]}`。

- 动作配置只在启动时读取，修改后需要正常重启 NeroNet。文件有错误时，NeroNet 跳过出错的部分并在日志里警告，默认动作和文件里有效的部分照常生效。
- 旧版本的档案 `astrbot`、`qqbridge`、`qqbridge-stickers`、`message-read`、`qzone` 里的动作现在都默认开放。旧文件里写着这些档案也能正常读取，只是不再起作用，可以删掉。
- 调用没有开启的动作返回 `retcode 1404`，wording 为 `NERONET_ACTION_DISABLED`；NeroNet 没有实现的动作同样返回 1404，wording 为 `NERONET_ACTION_NOT_SUPPORTED`。两种情况都会在日志里记一条 `actionRejected` 警告，同一个动作 10 分钟内只记一次。

### 按节点限制动作（严格模式）

一个 OneBot 节点（HTTP 服务、正向 / 反向 WebSocket、HTTP 上报）可以单独开启严格模式：只允许通过这个节点调用列出的动作，并可以限制参数。没有开启的节点照常按上面的动作权限工作。适合只需要少数动作的客户端，例如只用来发通知的程序。

在 `config\onebot_<机器人QQ>.json` 的节点里加 `actionPolicy`，保存后重启 NeroNet：

```json
{
  "name": "notify",
  "host": "127.0.0.1",
  "port": 3002,
  "accessToken": "……",
  "messageFormat": "array",
  "reportSelfMessage": false,
  "actionPolicy": {
    "allow": {
      "get_login_info": { "params": "none" },
      "send_private_msg": { "userIds": [123456789], "textOnly": true }
    }
  }
}
```

| 限制 | 含义 |
|---|---|
| `{}` | 允许这个动作，参数不限 |
| `"params": "none"` | 不能带任何参数 |
| `"userIds": [...]` | 调用作用的用户只能是其中之一 |
| `"groupIds": [...]` | 调用作用的群只能是其中之一 |
| `"textOnly": true` | 只用于发送消息的动作：消息只能是纯文本（字符串加 `"auto_escape": true`，或只有 text 段的数组），按原文发送，不解析 CQ 码；不能带其他字段 |

- `userIds`、`groupIds` 按调用实际作用的对象检查：`send_msg`、`send_forward_msg` 按 `message_type` 决定是群还是私聊；只给消息编号的动作（撤回、精华、表情回应等）按这条消息所在的群或私聊检查，消息不在 NeroNet 的消息库里时拒绝。只设了 `userIds` 时作用于群的调用一律拒绝，只设了 `groupIds` 时作用于用户的调用一律拒绝，拒绝的提示会写明对象应写进哪个名单；一个动作既能发给群也能发给人、却只配了一种名单时，启动时在日志里提示一次；群成员（例如禁言的 `user_id`）按所在的群检查。自定义动作只按参数里的 `user_id`、`group_id` 检查。
- 不针对具体群或人的调用照常执行，和 2.2 一样（例如 `get_friend_list`、取图片和语音的 `get_image`、`get_record`、修改机器人资料）。设了 `userIds` 或 `groupIds` 时只拒绝下面几类：
  - 作用于别人的：处理好友和加群申请；QQ 空间的发表、删除和权限修改，以及点赞、评论（不带 `target_uin` 时）；`_mark_all_as_read`。
  - 交出网页登录凭据的：`get_cookies`、`get_csrf_token`、`get_credentials`。
  - 没给群号、无法确定作用对象的写操作：群待办、`upload_forward_msg`。
- 群临时会话按 `userIds` 检查收件人，不检查借道的群。合并转发里按消息编号引用的消息，所在的群或私聊也要在名单里。
- 列表外的动作返回 `retcode 1404`（`NERONET_ACTION_DISABLED`），参数不符合限制返回 `retcode 1400`（`NERONET_ACTION_FORBIDDEN`），动作都不会执行。默认开放的动作、自定义动作和以后新增的动作也必须列出才能用；动作别名和带 `_async`、`_rate_limited` 后缀的调用按对应的动作处理。`message` 全部是 `node` 段时，还需要列出 `send_group_forward_msg` 或 `send_private_forward_msg`。
- `allow` 为空、缺少或格式不正确时，这个节点不允许任何动作。在管理界面保存格式不正确的设置会被拒绝，并说明原因。
- 快速操作（`.handle_quick_operation`、HTTP 上报的回答）的每一步也按这个节点的列表检查：`.handle_quick_operation` 本身写 `{}` 即可（给它写的 `userIds`、`groupIds` 不起作用，启动时在日志里提示一次），各步骤用到的动作（例如 `send_group_msg`、`send_private_msg`、`delete_msg`）再分别列出和限制。
- 管理界面的 API 调试按管理员身份调用，不受节点限制，也不能被节点借用。
- 角色为 Event 的 WebSocket 节点只推送事件，不执行任何动作。
- 管理界面「OneBot 配置」的节点设置里会显示这个节点允许的动作；目前只能在配置文件中修改。


### 音乐卡片

QQ 只接受签过名的音乐卡片，NeroNet 自己拼的卡片发不出去。发送 `music` 段需要在管理界面「系统配置 → 全局配置」填写「音乐签名服务」（`config\neronet.json` 的 `musicSignUrl`，重启后生效）：一个签名服务的地址，NeroNet 向它 POST `{"type":"qq","id":"歌曲 id"}`（自定义卡片为 `{"type":"custom","url","audio","title","singer","image"}`），它返回卡片 JSON。没有设置时 `music` 段返回 `retcode 1400`（`NERONET_MUSIC_SIGN_REQUIRED`）。设置后歌曲信息会发给这个服务，请只用你信任的服务。

### 调用方式

- 动作名加 `_async` 后缀时立即返回（`status` 为 `async`，`retcode` 为 1），动作在后台执行；加 `_rate_limited` 后缀时排队执行，每次间隔 500 毫秒。两者的执行结果都不返回，失败写入日志；同时最多 1000 个，超出时返回 `NERONET_TOO_MANY_BACKGROUND_CALLS`。
- 布尔参数可以写作 `true`/`false`、`1`/`0`、`yes`/`no`、`on`/`off`，不分大小写。
- 用表单或 GET 参数调用时，`message`、`messages` 可以是消息段的 JSON 文本；要原样发送这样的文字时加 `auto_escape=true`。POST 地址里的参数同样有效，与正文重复时以正文为准。
- HTTP 上报的回答是 JSON 时按快速操作执行，不要求 `Content-Type`。

### 2.1 新增的动作

下面的动作默认开放（群文件的修改类动作和群相册删除除外，它们在 `group-files` 档案里）。完整的参数和返回值见管理界面「API 终端」。

| 类别 | 动作 |
|---|---|
| 账号资料和状态 | `set_qq_profile`（昵称、个性签名、性别）、`set_self_longnick`、`set_qq_avatar`、`set_online_status`、`set_diy_online_status`、`set_input_status`、`set_friend_remark`、`send_like`（名片点赞，每次 1 到 20） |
| 表情回应和已读 | `set_group_reaction`、`get_msg_emoji_likes`、`get_emoji_likes`、`fetch_emoji_like`（回应的人，分页）、`_mark_all_as_read` |
| 群信息 | `get_group_honor_info`、`get_group_signed_list`、`get_group_at_all_remain`、`get_group_share_link`、`get_group_shut_list`、`get_group_info_ex`、`get_group_detail_info`（后两个与 `get_group_info` 相同） |
| 精华消息 | `get_essence_msg_list`（每条带 `message_id`，可直接用于 `get_msg` 和 `delete_essence_msg`）、`set_essence_msg`、`delete_essence_msg`；设置和移除需要机器人是群主或管理员 |
| 群文件 | 读取：`get_group_root_files`、`get_group_files_by_folder`、`get_group_file_system_info`；修改：`group-files` 档案里的 8 个群文件动作 |
| 收藏表情 | `send_custom_face`（按表情 ID 或 MD5 发送账号收藏里的表情）、`delete_custom_face`、`move_custom_face_to_front` |
| 转发 | `forward_friend_single_msg`、`forward_group_single_msg`（转发一条已存的消息）、`upload_forward_msg`（只上传合并转发，不发送，返回 `res_id`） |
| 群和好友 | `set_group_remark`、`set_group_sign`（群打卡）、`get_friends_with_category` |
| 文件和语音 | `get_file`、`download_file`（保存到数据目录的 `data\downloads\`，最大 100 MiB，保留一天）、`fetch_ptt_text`（语音转文字）；`get_flash_file_url`（收到的闪传文件的下载地址，带时效；`fileset_id` 取自收到的 `flash_file` 段）（2.3） |

### 2.2 新增的动作

| 动作 | 说明 |
|---|---|
| `.handle_quick_operation`、`.handle_quick_operation_async` | 对一个事件执行快速操作：回复、撤回、禁言、踢出，或同意、拒绝申请。每一步按对应动作的权限执行，例如没有开启 `group-admin` 时不能踢人；执行前先检查每一步，有一步不允许或参数不对时整个操作都不执行 |
| `get_rkey`（别名 `nc_get_rkey`） | 当前的图片 rkey（私聊和群） |
| `fetch_sys_faces` | 系统表情目录 |
| `search_sys_faces` | 按编号、名称或别名查找系统表情 |
| `fetch_super_face_id` | 系统表情是否按超级表情发送 |
| `get_rkey_server` | 当前的图片 rkey，写在一个对象里（`private_rkey`、`group_rkey`、`expired_time`） |
| `nc_get_user_status` | 用户的在线状态（`status`、`ext_status`） |
| `get_group_todo_list` | 群待办列表（`message_id`、`message_seq`、`text`、时间）；消息不在本地记录里时 `message_id` 为 null |
| `set_group_todo`、`complete_group_todo`、`cancel_group_todo` | 设置、完成、取消群待办，按 `message_id` 或 `group_id` 加 `message_seq` 指定消息；在 `group-notice` 档案里。设置需要机器人是管理员 |
| `get_qun_album_list` | 群相册列表（`album_id`、`name`、`photo_count`、创建者、时间）（2.2.1） |
| `upload_image_to_qun_album` | 上传一张图片到群相册：`group_id`、`album_id`（取自 `get_qun_album_list`）、`file`，`album_name` 可省略。上传中断时不会自动重传（2.2.1） |
| `get_group_album_media_list` | 群相册里的照片和视频，一次一页：`group_id`、`album_id`，下一页传上次的 `next_attach_info` 作 `attach_info`（2.3） |
| `del_group_album_media` | 删除群相册里的一张照片或一个视频（`group-files` 档案）：`group_id`、`album_id`、`lloc`（也可写作 `media_id`，填列表里的 `media_id` 或 `lloc`）。在相册前 50 页里找不到时报“找不到”（2.3） |
| `set_group_album_media_like` / `cancel_group_album_media_like` | 群相册点赞和取消：`group_id`、`album_id`、`batch_id`，给其中一项时加 `lloc`（2.3） |
| `clean_cache` | 清空图片缓存和下载目录，返回删除的文件数 |
| `get_online_clients` | 机器人账号的在线设备。QQ 在设备变化时推送完整列表，这里返回本次运行中最近一次推送的列表；还没收到推送时为空 |
| `set_group_kick_members` | 批量移出群成员，在 `group-admin` 档案里 |
| `comment_qzone` | 评论说说（`tid`、`content`，可选 `target_uin` 和一张图片），返回 `comment_id` |
| `get_group_admin_settings` | 群设置的当前值：加群方式和问题、搜索、成员权限、新成员能否看历史 |
| `set_group_add_option` | 加群方式：`add_type` 1 允许任何人、2 需要验证、3 不允许、4 回答问题（按答案验证，需 `group_question`、`group_answer`）、5 回答问题由管理员审核（需 `group_question`） |
| `set_group_search` | 能否被搜到：`no_finger_open`（关键词）、`no_code_finger_open`（群号），1 关闭、0 开启 |
| `set_group_new_member_history_visibility` | 新成员能否看到入群前的消息（`visible`） |
| `set_group_member_permissions` | 普通成员能否上传相册、发起临时会话、创建群聊；只有群主能改 |
| `set_group_portrait` | 设置群头像：`file` 为允许目录里的图片、http(s) 地址或 base64；需要管理员 |
| `delete_friend` | 删除好友（`block` 为 true 时同时拉黑），在 `requests` 档案里 |
| `upload_file_stream`、`download_file_stream`、`download_file_image_stream`、`clean_stream_temp_file` | Stream API：客户端不在这台电脑上时分块上传、下载文件。上传完成后返回本机路径，可以直接用在消息段里；下载只能用 WebSocket，只读取流式目录、下载目录里的文件和收到的图片 |

群设置动作都在 `group-admin` 档案里，需要机器人是群主或管理员。成员权限、新成员看历史修改后会重新读取一次，QQ 没有生效时返回失败。

别名：`get_ptt_text`、`get_record_text`（即 `fetch_ptt_text`），`upload_foward_msg`（即 `upload_forward_msg`），`send_group_sign`（即 `set_group_sign`）。别名的权限跟随原动作。

自定义动作：把动作脚本（`.mjs` 文件）放在数据目录的 `config\custom-actions\` 里，重启 NeroNet 后生效。脚本可以声明需要的 QQ 内部命令（只限 `OidbSvcTrpcTcp`，最多 64 个）。

## 9. 固定目录部署（可选）

需要把程序和数据分开放、限定只能在指定目录和指定电脑上运行，或者在一台电脑上运行多个机器人时，使用部署配置。

1. 把 `docs\deployment.example.json` 复制到 NeroNet 文件夹之外，例如 `C:\NeroNet-config\deployment.json`，然后修改：

   | 字段 | 含义 |
   |---|---|
   | `qqExecutable` | `QQ.exe` 的完整路径。只有这个程序的进程会被接入 |
   | `installRoot` | 安装目录的上级目录，例如 `C:\NeroNet`。NeroNet 只能从这个目录内启动 |
   | `homeRoot` | 数据目录的上级目录，例如 `C:\NeroNet-data` |
   | `mode` | 填 `portable` |
   | `allowedComputerName` | 填电脑名时，这份配置只能在该电脑上使用；不限制时填 `null` |
   | `managementHosts` | 管理界面允许监听的地址，默认只有本机。只接受本机地址和内网地址 |
   | `nativeRoot`（可选） | 允许使用的 Native 组件目录的上级目录，默认与 `installRoot` 相同 |

   这个文件里不要写密码或令牌。NeroNet 会检查真实路径（包括目录链接）；使用部署配置时，安装目录和数据目录不能互相包含。

2. 校验并安装到新目录（可选；也可以直接把包解压到 `installRoot` 下的一个目录）。在解压出来的包里运行：

   ```powershell
   $node       = 'C:\Tools\node-v24.22.1-win-x64\node.exe'   # 带 Node 的包：(Resolve-Path .\node.exe).Path
   $deployment = 'C:\NeroNet-config\deployment.json'
   .\scripts\Test-NeroNet.ps1 -NodePath $node
   .\scripts\Install-NeroNet.ps1 -NodePath $node -DeploymentProfile $deployment -Destination 'C:\NeroNet\2.3.3'
   ```

   安装脚本把文件复制到一个新目录并再次核对。目标目录已存在时拒绝执行，不会覆盖旧版本。

3. 启动和停止（不需要先做第 2 步，在新打开的 PowerShell 里也可以直接运行）：

   ```powershell
   Set-Location 'C:\NeroNet\2.3.3'
   $node       = 'C:\Tools\node-v24.22.1-win-x64\node.exe'   # 带 Node 的包：'.\node.exe'
   $deployment = 'C:\NeroNet-config\deployment.json'
   & $node .\app\index.mjs start -DeploymentProfile $deployment -HomeDirectory 'C:\NeroNet-data\bot'
   & $node .\app\index.mjs stop -HomeDirectory 'C:\NeroNet-data\bot'
   .\scripts\Export-Diagnostics.ps1 -HomeDirectory 'C:\NeroNet-data\bot'   # 导出诊断包
   ```

   包里带 `node.exe` 时，也可以直接用 `start.bat -DeploymentProfile <文件> -HomeDirectory <目录>` 和 `stop.bat -HomeDirectory <目录>`。2.x 的 `scripts\Start-NeroNet.ps1`、`Stop-NeroNet.ps1` 仍然可以用（参数相同），它们会转到同样的命令，3.0 时删除。

   每个机器人使用自己的数据目录。`-BotPid`、`-AdminPid` 的用法与第 3 节相同。更新时把新版本安装到新目录，用同一份部署配置和数据目录启动；`-NativeDirectory` 只能指向与当前包的清单完全一致的 Native 组件。

`scripts\Test-NeroNet.ps1` 证明文件完整，不是发布者签名。

## 10. QQ 空间

QQ 空间的动作默认开放，空间黑名单除外（`qzone-admin` 档案）。不需要填写 Cookie，NeroNet 用已登录的机器人 QQ 取得空间的登录态。

| 动作 | 参数 | 返回 |
|---|---|---|
| `send_qzone_msg` | `content` 正文（必填）；`images` 图片数组，最多 9 张，可以是 `base64://`、`http(s)://`、`file://` 或本地路径；`ugc_right` 查看权限，默认 1；`target_uins` QQ 号数组，权限为 16 或 128 时必填 | `{tid, time}` |
| `delete_qzone_msg` | `tid` | 无 |
| `get_qzone_msg_list` | `target_uin`（省略为机器人自己）、`pos`（默认 0）、`num`（1 到 40，默认 20） | `{total, pos, num, msglist}` |
| `get_qzone_msg_detail` | `tid`、`target_uin`、`pos`、`num`（评论分页） | `{tid, uin, content, time, images, comment_num, comments, ugc_right}` |
| `set_qzone_msg_right` | `tid`、`ugc_right`、`target_uins` | `{tid, ugc_right, target_uins, confirmed}` |

查看权限 `ugc_right`：1 所有人可见，4 好友可见，16 只有 `target_uins` 中的好友可见，64 仅自己可见，128 `target_uins` 中的好友不可见。

**注意：`send_qzone_msg` 不传 `ugc_right` 时是所有人可见。** 试用时建议明确传 `ugc_right: 64`（仅自己可见），确认无误后再放开。

失败时返回的 `wording` 以错误编号开头，后面是原因、出错的阶段和处理办法：

| 错误编号 | 含义 |
|---|---|
| `NERONET_QZONE_PARAM_INVALID` | 参数不正确（`retcode 1400`） |
| `NERONET_ACCOUNT_OR_NETWORK_UNAVAILABLE` | 机器人 QQ 不在线，没有发出（可以重发；OneBot 配置“断线时的发送”开启后会先等待恢复） |
| `NERONET_SEND_WAIT_TIMEOUT` | “断线时的发送”开启时：QQ 已恢复在线，但等待时间用完了，这条没有发出（可以重发） |
| `NERONET_SEND_PARTIAL` | 一个请求拆成多条消息发送，已发出一部分后失败（离线、被 QQ 拒绝等，原因附在后面），不要整条重发 |
| `NERONET_REPLY_TIMEOUT_NOT_RETRIED` | QQ 没有在时限内回应，结果不确定，重发可能重复 |
| `NERONET_WEB_CREDENTIALS_UNAVAILABLE` | 没有取得空间的登录态 |
| `NERONET_QZONE_AUTH_EXPIRED` | QQ 空间不接受当前登录态（已自动刷新过一次） |
| `NERONET_QZONE_VERIFICATION_REQUIRED` | QQ 空间要求人工验证，需要用机器人账号手动完成 |
| `NERONET_QZONE_PERMISSION_DENIED` | 没有权限 |
| `NERONET_QZONE_RATE_LIMITED` | QQ 空间提示操作频繁，过一段时间再试 |
| `NERONET_QZONE_POST_NOT_FOUND` | 说说不存在或已经删除 |
| `NERONET_QZONE_DELETE_NOT_CONFIRMED` | QQ 空间接受了删除请求，但说说仍然存在；过一会儿再删一次 |
| `NERONET_QZONE_UPLOAD_FAILED` | 某一张图片读取或上传失败，说说没有发表；提示里写明是第几张 |
| `NERONET_QZONE_OUTCOME_UNKNOWN` | 请求已发出但没有收到结果，可能已经生效；NeroNet 不会自动重发，请先到空间核对 |
| `NERONET_QZONE_NETWORK_FAILED` | 连接 QQ 空间失败 |
| `NERONET_QZONE_RESPONSE_INVALID` | QQ 空间的响应无法识别 |
| `NERONET_QZONE_REMOTE_ERROR` | QQ 空间返回的其他错误，提示里带有原始的 code 和 subcode |
| `NERONET_QZONE_BUSY` | 同时等待处理的空间请求太多 |
| `NERONET_SESSION_CHANGED` | NeroNet 正在停止或账号会话已变化，结果没有交付 |

使用时注意：

- 每条说说最多 9 张图片，单张不超过 10 MiB，合计不超过 40 MiB，正文不超过 10000 字。这些是 NeroNet 自己的限制，不是 QQ 空间公布的上限。
- 任何一张图片失败，整条说说都不会发表；这时已经上传的图片会留在机器人账号的空间相册里，NeroNet 不能代为删除。
- 发表、删除、修改权限的请求发出后如果没有收到结果（超时、断线），会返回 `NERONET_QZONE_OUTCOME_UNKNOWN`，NeroNet 不会自动重发，请先到空间核对。
- 删除后 NeroNet 会读回确认。测试中遇到过一次：带图说说发表 4 秒后删除，QQ 空间返回成功但说说还在。遇到这种情况 NeroNet 会等一下再删一次，仍然存在时返回 `NERONET_QZONE_DELETE_NOT_CONFIRMED`。
- 修改权限时 QQ 空间要求重新提交整条说说，NeroNet 会先读取原文再提交，并在修改后读回确认。
- 说说列表每页最多 40 条。测试账号上，列表的第一条线路一直返回“使用人数过多”，NeroNet 会改用第二条线路；两条线路都不可用时返回 `NERONET_QZONE_RATE_LIMITED`。
- QQ 空间要求人工验证时，NeroNet 会返回 `NERONET_QZONE_VERIFICATION_REQUIRED`，不会绕过验证。
- QQ 空间的登录态只保存在内存里，停止、掉线后作废，不写入日志、运行记录和备份。
- NeroNet 访问 QQ 空间时使用和下载图片相同的网络设置（包括代理）。
