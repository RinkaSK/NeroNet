# 在安卓手机上运行 NeroNet（PRoot）

适用版本：2.3.1。**实验性支持**：只支持 Termux 的 proot-distro 安装的 Ubuntu。

在手机上用 Termux 装一个 Ubuntu，在里面运行 Linux QQ 和 NeroNet。不需要 root，不需要电脑。

准备：
- 64 位安卓手机（ARM64）。
- 机器人号：专给机器人用的 QQ 号，建议用小号。登录时要在另一个装了手机 QQ 的设备上扫码，或者在这部手机的 QQ 里切换到机器人号扫码。

限制：
- 只在 ARM64 Linux 上的 PRoot 和安卓 14 模拟器（4 GB 内存）上测试过，没有在真实手机上测试。
- 部分手机会在后台结束 Termux，内存小的手机可能运行不了 QQ。
- 其他自带 Ubuntu 的安卓 App 没有测试过。
- 不要把 NeroNet 放在手机存储（`/sdcard`、`/storage`）里，请在 Ubuntu 里 `cd ~` 后解压。

## 1. 安装 Termux 和 Ubuntu

1. 从 [F-Droid](https://f-droid.org/packages/com.termux/) 或 [GitHub](https://github.com/termux/termux-app/releases)（选 `arm64-v8a` 的 apk）安装 Termux。
2. 在系统设置里把 Termux 的电池优化改为“不限制”。
3. 关闭安卓的子进程限制（安卓 12 及以上）。QQ 会开十几个子进程，系统发现后会随时结束它们，表现为 QQ 隔一阵子自己退出：
   - 安卓 14 及以上：设置 → 开发者选项 → 打开“停用子进程限制”（部分手机叫“停用对子进程的限制”）。
   - 安卓 12、13：用电脑的 adb；或在 Termux 里 `pkg install android-tools`，在开发者选项的“无线调试”里用配对码配对（`adb pair <IP:配对端口>`），再 `adb connect <IP:端口>`。然后执行一次：

     ```sh
     adb shell "settings put global settings_enable_monitor_phantom_procs false"
     adb shell "device_config set_sync_disabled_for_tests persistent; device_config put activity_manager max_phantom_processes 2147483647"
     ```
   - 部分厂商的系统重启后会恢复这项设置，QQ 又开始自己退出时再执行一次。
4. 打开 Termux，运行：

   ```sh
   termux-wake-lock
   pkg upgrade -y
   pkg install proot-distro
   proot-distro install ubuntu
   proot-distro login ubuntu
   ```

   最后一行进入 Ubuntu，提示符变成 `root@localhost`。**下面的命令都在 Ubuntu 里运行。**

## 2. 安装 QQ 和依赖

```sh
apt update
apt install -y wget libasound2t64 xvfb fonts-wqy-microhei xdotool imagemagick zbar-tools qrencode
```

提示找不到 `libasound2t64` 时（Ubuntu 22.04），把它换成 `libasound2`。缺少这个声音库时 QQ 无法启动。

在 [QQ Linux 版官网](https://im.qq.com/linuxqq/) 长按 **ARM64 的 deb** 下载按钮，复制链接，然后：

```sh
wget -O linuxqq.deb "<复制的链接>"
apt install -y ./linuxqq.deb
```

## 3. 安装 NeroNet

使用**带 Node 的 arm64 包**，不需要另装 Node.js：

```sh
cd ~
wget https://github.com/RinkaSK/NeroNet/releases/download/v2.3.1/NeroNet-2.3.1-linux-arm64-with-node.tar.gz
tar -xzf NeroNet-2.3.1-linux-arm64-with-node.tar.gz
cd NeroNet-2.3.1-linux-arm64-with-node
```

有更新的版本时，把命令里的 `2.3.1` 换成[发布页](https://github.com/RinkaSK/NeroNet/releases/latest)上的版本号。

## 4. 启动和登录

```sh
./start.sh
```

NeroNet 会自动识别 PRoot，启动虚拟显示和 QQ，不需要改配置。第一次需要扫码登录：

1. 打开 Termux 左侧的侧边栏，点 **NEW SESSION** 开一个新会话。
2. 在新会话里运行：

   ```sh
   proot-distro login ubuntu
   cd ~/NeroNet-2.3.1-linux-arm64-with-node
   ./login-qr.sh
   ```

   升级过的 NeroNet 文件夹名不变，仍是第一次解压时的版本号，进入原来的文件夹即可；`~` 里只有一个 NeroNet 文件夹时也可以用 `cd ~/NeroNet-*/`。

3. 终端里会显示二维码（显示不全时把手机横过来）。用另一台设备上机器人号的手机 QQ 扫码；只有这一部手机时，先截图，在 QQ 里切换到机器人号，打开“扫一扫 → 相册”选择截图。
4. 确认登录时勾选“下次登录无需手机确认”。接入后命令自动结束，以后重启不用再扫码。

## 5. 管理界面和接入机器人框架

在手机浏览器里打开 `http://127.0.0.1:5099`。初始密码在 `data/webui-initial-password.txt`：

```sh
cat data/webui-initial-password.txt
```

第一次登录后确认使用须知，按页面要求设置新密码，再用新密码登录。OneBot 服务默认是 HTTP `127.0.0.1:3000` 和正向 WebSocket `127.0.0.1:3001`，访问令牌在「OneBot 配置」里查看。接入 AstrBot 等框架见 README 的[接入机器人框架](../README.md#接入机器人框架)。

## 6. 日常使用

- **不要关闭运行 `./start.sh` 的那个 Termux 会话**，它结束时 NeroNet 和 QQ 也会结束。可以切到后台、锁屏。
- 停止：在另一个会话里进入 Ubuntu 和 NeroNet 目录，运行 `./stop.sh`。它只停止 NeroNet，QQ 和虚拟显示继续运行，下次 `./start.sh` 直接接入。要全部退出，在手机的“设置 → 应用 → Termux”里点“强行停止”。
- 手机重启后：打开 Termux，依次运行 `termux-wake-lock`、`proot-distro login ubuntu`、`cd ~/NeroNet-2.3.1-linux-arm64-with-node`（升级过的进原来的文件夹，见第 4 节）、`./start.sh`。勾选过自动登录的话不用再扫码。
- QQ 的登录信息保存在 Ubuntu 里的 `~/.config/QQ`，不跟着 NeroNet 目录走：在同一个 Ubuntu 里再解压一份 NeroNet，QQ 会自动登录同一个机器人号，别处正在运行的这个号会被顶下线。需要分开时，先运行 `./stop.sh` 并退出 QQ，再用 `XDG_CONFIG_HOME="$HOME/.config/neronet-2" ./start.sh` 启动（之后每次启动都要带上）。

## 7. 更新

在管理界面「关于与版本」里更新，或者下载新版本的带 Node 的 arm64 包，在 NeroNet 目录里运行（会自动核对发布签名；连不上 GitHub 时会询问是否继续，输入 继续 或 y）：

```sh
./upgrade.sh <新版本的 .tar.gz>
```

`data` 里的配置和登录信息保留。

## 8. 常见问题

| 现象 | 处理 |
|---|---|
| 提示“QQ 启动后立即退出了”，QQ 输出里有 `libasound.so.2` | 没装声音库，按第 2 节安装 |
| `./login-qr.sh` 一直显示“等待 QQ 启动” | 先在另一个会话里运行 `./start.sh` |
| 过一会儿 NeroNet 和 QQ 都没了 | 系统在后台结束了 Termux：检查电池优化是否为“不限制”、是否运行了 `termux-wake-lock`；部分手机还要在“后台管理”里允许 Termux 后台运行 |
| NeroNet 还在，QQ 隔一阵子自己退出 | 安卓结束了 QQ 的子进程：按第 1 节第 3 步关闭子进程限制 |
| 终端显示 `[Process completed (signal 9)]` | 安卓 12 起的子进程限制结束了进程：按第 1 节第 3 步关闭子进程限制，然后重新进入 Ubuntu 运行 `./start.sh`：上次残留的 NeroNet、QQ（包括主程序已退出后留下的 QQ 子进程）和虚拟显示会自动结束，再重新启动 |
| 锁屏或切换 Wi-Fi、流量后机器人掉线 | 网络断开时 NeroNet 会等 QQ 重新连上，期间的消息在恢复后补推（需开启：管理界面「OneBot 配置」→「离线消息补推」）。锁屏后断网的手机，在 Wi-Fi 设置里把“休眠时保持 Wi-Fi 连接”设为“始终” |
| 提示“这是 32 位系统” | 手机装的是 32 位安卓，不能运行，换一部 64 位安卓的手机 |
| 其他问题 | 运行 `./diagnostics.sh`，反馈时附上结果和 `data/launcher-failure.log`（如果有） |
