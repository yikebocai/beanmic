# BeanMic

**把安克 AI 录音豆（soundcore Work / D3200，含国内飞书版）变成 Mac 实时外置麦克风——MacBook 合盖也能用。**

[English](README.md)

## 双机自动跟随 · 一颗录音豆，两台 Mac

在 Mac mini 或 MacBook 上点一下想输入的文本框，等约半秒，**按一次录音豆开始听写，说完再按一次**。微信输入法把文字写入当前输入框，BeanMic 不会按回车发送。

每次开始听写时，BeanMic 根据两台 Mac 最近的键盘、鼠标和触控板操作选择目标。听写中途操作另一台电脑，当前这段仍留在原来的 Mac。**双击录音豆顶部**用于给录音添加重点标记，切换电脑无需双击。

| 使用场景 | 录音豆如何工作 |
| --- | --- |
| 两台 Mac 都在线 | 主机通过蓝牙收音。选中接收端时，主机通过局域网加密转发音频。 |
| 接收端离线或锁屏 | 新一段听写会使用已解锁的主机。 |
| 带 MacBook 外出 | 开启「智能独立模式」后，已解锁的 MacBook 连续约 6 秒找不到主机就开始尝试蓝牙直连。 |
| 回到主机附近 | 与主机的连接稳定约 3 秒，且听写和清理已结束后，MacBook 交还蓝牙，配对码保留。 |

### 首次配对

1. 两台 Mac 连接同一局域网，分别[安装 BeanMic](#编译与安装)、BlackHole 2ch 和微信输入法。微信语音输入的麦克风选 `BlackHole 2ch`，快捷键设为**左 Option + 左 Command**，开启「快捷键全局生效」。
2. **Mac mini** 选择「设为主机」并生成配对码。已有配对码可从菜单栏「自动跟随 → 查看配对码」获取。双机使用时保持主机唤醒。
3. **MacBook** 选择「设为接收端」，输入配对码。新配对默认勾选「智能独立模式」，从旧版升级的接收端可在「自动跟随」中启用。
4. 两端允许 BeanMic 使用「本地网络」和「辅助功能」，允许微信输入法使用麦克风。主机和需要直连的 MacBook 还需蓝牙权限。首次直连时按提示确认录音豆，等菜单显示「已连接」再开始。

> **升级后提示「麦克风不可用」？** 如果菜单显示「已接管旧录音」，先按一次结束旧录音，等两秒再按一次开始新听写。更多说明见[双机配对与故障排查](docs/auto-follow.zh-CN.md)。

## 为什么做 BeanMic？

Apple Silicon 和 T2 芯片的 MacBook 合盖后会从硬件层断开内置麦克风；而安克 AI 录音豆（特别是国内飞书版）默认不支持作为 macOS 系统外置麦克风使用。

**BeanMic** 是一个轻量的原生 macOS 菜单栏工具，通过蓝牙 BLE 直接接管录音豆的实时加密音频流（**48 kHz 全频带 Opus**），本地解密解码后实时送入 **[BlackHole 2ch](https://existential.audio/blackhole/)** 虚拟声卡。你电脑上原有的语音输入法（Chatterfly、Typeless、闪电说、Wispr Flow 等）直接选 `BlackHole 2ch` 即可收音，不用换输入法。

## 核心特性

- **48 kHz 实时虚拟麦克风**：基于系统原生 AudioToolbox 解码，端到端延迟约 0.3～0.5 秒。
- **两种使用模式**：
  - **常驻外置麦模式（推荐）**：录音豆常亮持续收音，按钮设为「仅麦克风」，语音输入仍由键盘快捷键（如 `fn`）触发——**0 冷启动延迟**，体验最顺手。
  - **按钮绑定快捷键模式（可选）**：把录音豆实体按钮绑定到 `fn`、`⌥ Space` 或 `⌃ Space`，按录音豆自动唤起/结束语音输入法（也支持键盘 `fn` 反向拉起录音豆）。微信输入法可选左 `⌥` + 左 `⌘`。
- **为全天常开而优化**：
  - 纯流式处理，常开一整天内存恒定不涨。
  - 系统切换音频设备、蓝牙波动重连或休眠唤醒时自动续接当前录音流。
  - 自动防止输入法的自动降音（Audio Ducking）把 `BlackHole 2ch` 压低或静音。
  - 停止录音后自动清理设备端产生的临时录音文件，不占存储空间。
  - 支持菜单栏一键 **开机自动启动** 与远程开关收音。
- **纯本地、零外部依赖**：纯 Swift 实现，不经过任何云端服务器。已在 macOS Apple Silicon + 固件 `04.92` 实测通过。

## 环境准备

- macOS 14+（推荐 Apple Silicon）
- Xcode / Swift 编译环境
- 安装虚拟声卡 **BlackHole 2ch**：

```bash
brew install blackhole-2ch && sudo killall coreaudiod
```

## 编译与安装

```bash
git clone https://github.com/yikebocai/beanmic.git
cd beanmic
chmod +x scripts/build-app.sh
./scripts/build-app.sh
open ~/Applications/BeanMic.app
```

## 单机使用

首次启动选择「仅本机」。已配对的 MacBook 外出时可保持接收端角色，使用「智能独立模式」保留配对码。

1. 首次启动按系统弹窗授予 **蓝牙权限**。
2. 在 **系统设置 → 声音 → 输入**（或语音输入法设置内）将麦克风设为 **`BlackHole 2ch`**。
3. 按一下录音豆开机收音（或在菜单栏点「立即开启录音豆收音」）：
   - **推荐用法**：按钮绑定保持「仅麦克风」，日常直接按键盘 `fn` 触发语音输入法，秒出无冷启动延迟。
   - **按键触发用法**：在菜单栏将按钮绑定切为 `fn` / `⌥ Space` / `⌃ Space`，并按提示开启「辅助功能」权限即可。

### 微信输入法（WeType）

1. 在微信输入法的「语音输入」设置中，将「启动语音输入」设为**左 Option + 左 Command**，麦克风选 `BlackHole 2ch`。如需在其他输入法下触发，请开启「快捷键全局生效」。
2. 在 BeanMic 菜单栏的「按钮绑定」中选择「左 ⌥ + 左 ⌘（微信输入法）」，并授予 BeanMic「辅助功能」权限。
3. 等录音豆连接并处于待机状态，在输入框中放好光标。按一次录音豆开始听写，再按一次结束。微信输入法将文字写入输入框，BeanMic 不会按回车。菜单栏的「开始收音」和「停止收音」也能触发这组操作。

此模式不监听键盘 `fn`。重新连接正在录音的设备不会触发新的听写。macOS 14.2 及以上版本会尝试根据微信输入法的麦克风使用状态避免重复触发。如果无法获取状态，建议全程用录音豆控制同一次听写。

## 需要绑定密钥认证的固件（如飞书版 `05.00`）

部分要求连接认证的固件（如飞书版 `05.00`）在未完成 `0B/8B` 绑定密钥认证前，会对 `1A/07`（实时流）和 `1B/0E`（文件列表）返回 `0xFF`。

- **保留无凭据旧路径**：未放置凭据文件时，BeanMic 不发送任何认证帧，`04.82` / `04.92` 等无需认证的固件行为完全不变。
- **仅读取外部已有凭据**：BeanMic 刻意**不内置**绑定/解绑（`0B/87`）功能。需要通过外部工具（如 [imraywang/openbean#3](https://github.com/imraywang/openbean/pull/3) 提供的 CLI）生成 `d3200-auth.json`，并设置权限为 `chmod 600`。
- **查找顺序**（命中第一个存在的文件）：
  1. 环境变量 `BEANMIC_AUTH_FILE`（如已设置）
  2. `~/.local/share/beanmic/d3200-auth.json`
  3. `~/Library/Application Support/openbean/d3200-auth.json`
- **文件格式**：
  ```json
  {"accountId": "<账号ID>", "bindingKeyHex": "<64位十六进制密钥>"}
  ```
  （可选字段 `"email"` 仅在显式提供时会于 `0B/8B` 前发送 `0B/03`。）
- **解绑与重绑风险**：仅未绑定状态的录音豆可接受新绑定；在官方 App 中解绑**可能清空录音豆上的现有录音**，且之后重新绑回官方 App 会令 Mac 端密钥失效。

## 已知限制

- 录音豆仅在录音状态下推流，未录音时虚拟麦克风输出静音。
- 物理按键本身存在约 0.5～1 秒的硬件起录延迟，因此桌面办公场景更推荐使用「常驻外置麦 + 键盘快捷键」模式。
- 建议暂不随意升级官方新固件，避免蓝牙认证协议变更影响连接。

## 致谢

- 底层设备协议库基于 [imraywang/openbean](https://github.com/imraywang/openbean) 的 `OpenBeanKit`（Apache-2.0），`0B/8B` 绑定密钥连接认证适配自 [@verkyyi](https://github.com/verkyyi) 在 [imraywang/openbean#3](https://github.com/imraywang/openbean/pull/3) 中的贡献。
- 协议逆向参考了 [tacshi/Soundcore](https://github.com/tacshi/Soundcore) 社区文档。

## 协议

[Apache License 2.0](LICENSE)，详见 [NOTICE](NOTICE)。
