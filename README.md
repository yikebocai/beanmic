# BeanMic

**Use your Anker soundcore Work (D3200 / Feishu AI Recording Bean) as a real-time macOS external microphone — works even in MacBook clamshell mode.**

[中文说明](README.zh-CN.md)

## 1.5.2 · Recorder icons

The blue and white app icon shows a round recorder with a waveform cutout. The menu bar icon follows the system foreground color. An outlined disc means ready, a solid disc with a waveform means audio is active, an exclamation mark means audio was interrupted, and a slash means disconnected. When the recorder or case is below 20% and isn’t charging, a small battery appears at the lower right. Hover over the icon to see which component needs charging and its remaining charge.

## 1.5.1 · Low battery alerts

The Mac connected over Bluetooth checks the recorder and its charging case separately. Each new reading below **20%** triggers a notification for the parts that are not charging. At exactly 20% there is no alert. When both need charging, one notification lists both levels. BeanMic checks at connection, on device updates and every five minutes while connected. An unplugged part that is still low also triggers a reminder.

Allow notifications for BeanMic in System Settings and use **Test Low Battery Alert** in the menu to check delivery. The menu bar shows a battery badge even if notifications are muted.

## 1.5.0 · Follow the current input source

Switch to WeType or [Doubao IME for Mac](https://ime.doubao.com/pc) in the target text field. Tap **Left Option + Left Command** and finish with **Space**. The recorder button follows the same selection. BeanMic chooses the Mac first, then reads its keyboard input source locally. ABC and other unsupported sources skip activation. Switching input sources mid-sentence keeps the original IME responsible for finishing it.

| BeanMic shortcut set | WeType voice shortcut | Doubao hands-free shortcut |
| --- | --- | --- |
| Host or Local Only | Left Control + Left Shift + 9 | Left Control + Left Shift + 7 |
| Receiver, including Smart Standalone | Left Control + Left Shift + 8 | Left Control + Left Shift + 6 |

Configure only the IMEs you use. Select **BlackHole 2ch** in each. Disable push-to-talk in WeType and global activation in Doubao. Remove any conflicting hold shortcut. Doubao may display Shift + 7 and Shift + 6 as & and ^. **Reserve Left Option + Left Command for BeanMic**. IMEs that listen for the same global shortcut can bypass coordination. Compatibility mode is WeType only. See the [setup and test guide in Chinese](docs/unified-hotkey.zh-CN.md).

## 1.4.2 · Sync the host recorder

Update both Macs to 1.4.2 and connect them once on the same network. The receiver automatically saves the recorder serial number (SN) over the paired, encrypted connection. Once **Synced from Host** appears, Smart Standalone can find the recorder offline without another selection. Each Mac verifies the full serial over Bluetooth using its own local Bluetooth ID.

- Changing or forgetting the recorder on the host updates the receiver. Offline receivers keep the last synced serial and refresh on reconnect.
- A manual selection on the receiver takes priority. Choose **Use Host Recorder** from the saved SN submenu to switch. To choose independently, turn off **Auto Follow → Sync Recorder SN from Host**.
- The cache is specific to the current pairing. Check **Dictation Status** on the host for confirmation. Older peers can still stream audio.

## 1.4.1 · Choose your recorder by serial number

If no serial has been saved or synced, check the **SN** in the list, select your recorder, then choose **Connect and Remember**. If the label shows 12 characters, compare the last 12. Even a single candidate requires a selection. If yours is missing, wake it and choose **Scan Again**. Cancel if unsure.

Each Mac saves the full serial after a successful connection. BeanMic checks that serial again whenever it reconnects, even when the Bluetooth ID changes. To change recorders, forget the saved serial in its menu. Mac pairing stays intact.

## 1.4.0 · Automatic microphone switching on MacBook

Use 1.4.0 on both Macs with coordinated dictation enabled. Keep **BlackHole 2ch** selected in WeType. On the receiver, **Auto Follow → Use Built-in Microphone When Recorder Is Off** is on by default. Away from the host, enable Smart Standalone and allow about six seconds for direct mode.

- With the recorder stopped or disconnected, open the MacBook lid, click a text field and press **Left Option + Left Command**. The first time, allow BeanMic microphone access, refocus the field and press the shortcut again. Press **Space** to commit and release the built-in microphone.
- Start recording to switch back to the recorder, even during a sentence. Space ends the sentence. Stop the recorder with its button to use the built-in microphone on the next shortcut.
- Only a selected receiver can use its built-in microphone. BeanMic feeds that audio to local BlackHole only, leaves the system default unchanged and never forwards that audio to the host. The host still needs the recorder.

## 1.3.3 · English and Simplified Chinese

Open the BeanMic menu and choose **Language / 语言 → English** or **简体中文**. This setting is local to each Mac and takes effect immediately. Existing installations retain Chinese until you switch. New installations use the first supported language in macOS preferences.

The selected IME handles speech recognition. You can dictate in English or mix Chinese and English without changing the BeanMic interface.

## 1.3.2 · Universal Control and Smart Standalone

Bluetooth handoff requires at least 1.3.2 on the host and 1.3.1 on the receiver. After losing both its physical LAN and the paired Smart Standalone receiver, an idle host can release Bluetooth even if a VPN tunnel stays up. WeType still needs internet access on the Mac handling dictation. Wait for the MacBook to connect directly. Press the recorder button to start recording, use Space to finish a sentence, and press Left Option + Left Command for the next sentence. Skip the button if the recorder is already recording.

For coordinated dictation on macOS 14.2+, migrate both Macs using the [setup and validation guide](docs/unified-hotkey.zh-CN.md). Set WeType and BeanMic to Left Control + Left Shift + 9 on the host and Left Control + Left Shift + 8 on the receiver. Use Left Option + Left Command for everyday dictation. The previous WeType binding below is for compatibility mode only.

## Auto Follow for two Macs

Click a text field on your Mac mini or MacBook, wait about half a second, then **press the recorder button once to start dictation and again to finish**. The selected IME inserts the text into the focused field. BeanMic never presses Return.

At the start of each dictation, BeanMic selects the Mac with the most recent keyboard, mouse or trackpad activity. The selection stays fixed until you finish. Double-tapping the top of the recorder marks a highlight. Switching Macs requires no extra button press.

| Scenario | What happens |
| --- | --- |
| Both Macs are online | The host connects to the recorder over Bluetooth. When the receiver is selected, the host forwards encrypted audio over the LAN. |
| The receiver is offline or locked | New dictation sessions go to the unlocked host. |
| You take the MacBook away | With Smart Standalone enabled, the unlocked MacBook starts trying to connect over Bluetooth after about six seconds without the host. |
| You return | Once the host connection has been stable for about three seconds and dictation and cleanup have finished, the MacBook releases Bluetooth. Pairing stays intact. |

### Pair the Macs

1. Connect both Macs to the same Bonjour-enabled LAN. [Install BeanMic](#build--install), BlackHole 2ch and your input method on both. Select `BlackHole 2ch` and use the distinct shortcut sets from the 1.5.0 table above.
2. **Mac mini** — Choose **设为主机** and generate a pairing code. To view an existing code, use **自动跟随 → 查看配对码**. Keep the host awake while using both Macs.
3. **MacBook** — Choose **设为接收端** and enter the code. New receivers have Smart Standalone checked by default. Existing receivers can enable **智能独立模式** under **自动跟随**.
4. Allow Local Network and Accessibility access for BeanMic and microphone access for each IME on both Macs. Allow Bluetooth on the host and on any MacBook using Smart Standalone. Confirm the recorder when prompted on first direct use and wait for **已连接**.

### Multiple dictations in one recording (1.2.2)

Use toggle mode in WeType or hands-free mode in Doubao. On macOS 14.2 or later with Accessibility enabled, press **Space** to finish dictation. Letters, digits and punctuation also work. BeanMic consumes that press and the IME inserts the text. **The recorder keeps recording** until you stop it with the hardware button.

For the next sentence, click a text field on the desired Mac, wait about half a second and tap **Left Option + Left Command**. Reconnecting to an ongoing recording restores local audio and preserves the file without opening WeType. See the [Chinese pairing guide](docs/auto-follow.zh-CN.md).

## Why BeanMic?

Apple Silicon and T2 MacBooks physically disconnect the built-in microphone when the lid is closed. Meanwhile, the **soundcore Work (D3200)** wearable clip-on recorder (including the domestic Feishu edition) isn't exposed as a standard macOS audio input device.

**BeanMic** is a lightweight native macOS menu bar app that bridges the recorder's encrypted BLE live audio stream (**48 kHz full-band Opus**) directly into **[BlackHole 2ch](https://existential.audio/blackhole/)**, so any macOS voice input method (Chatterfly, Typeless, Wispr Flow, Superwhisper, Apple Dictation, etc.) or app can use it as a regular external microphone.

## Features

- **48 kHz live virtual microphone**: Decrypts and decodes the D3200 BLE live audio stream via Apple AudioToolbox and routes it directly to `BlackHole 2ch`.
- **Two usage modes**:
  - **Always-On Mic Mode (Recommended)**: Keep the recorder running continuously and trigger your voice input method with your regular keyboard shortcut (e.g., `fn`). Zero cold-start latency.
  - **Button → Shortcut Mode**: Optionally bind the recorder's physical button to synthesize `fn`, `⌥ Space`, or `⌃ Space` on macOS (plus optional reverse sync when pressing keyboard `fn`). WeType users can also select Left `⌥` + Left `⌘`.
- **Built for all-day use**:
  - Constant O(1) memory streaming (no unbounded frame accumulation).
  - Auto-recovers when macOS audio routes change (`AVAudioEngineConfigurationChange`) or when Bluetooth reconnects mid-recording.
  - Protects `BlackHole 2ch` against input-method audio ducking/muting.
  - Auto-cleans temporary recordings from the device when a session stops.
  - Native **Launch at Login** support.
- **Zero cloud, zero external dependencies**: Pure Swift using Apple frameworks (`CoreBluetooth`, `CryptoKit`, `AudioToolbox`, `AVFoundation`, `CoreAudio`). Tested on macOS Apple Silicon with firmware `04.92`.

## Prerequisites

- macOS 14+ (Apple Silicon recommended)
- Xcode / Swift toolchain (`swift build`)
- [BlackHole 2ch](https://existential.audio/blackhole/) virtual audio driver:

```bash
brew install blackhole-2ch && sudo killall coreaudiod
```

## Build & Install

```bash
git clone https://github.com/yikebocai/beanmic.git
cd beanmic
chmod +x scripts/build-app.sh
./scripts/build-app.sh
open ~/Applications/BeanMic.app
```

## Single-Mac setup

Choose **仅本机** on first launch. If your MacBook is already paired, keep it in receiver mode and use Smart Standalone to retain the pairing when away from the host.

1. Grant **Bluetooth** permission when macOS prompts on first launch.
2. In **System Settings → Sound → Input** (or inside your voice input app), select **`BlackHole 2ch`**.
3. Press the button on your soundcore Work (or click **Start Recording** in the BeanMic menu bar).
   - **Recommended**: Keep button binding set to **Mic Only** and use your normal keyboard hotkey (`fn`, etc.) in your voice input app for instant zero-latency dictation.
   - **Optional**: If you want the recorder's button to trigger a macOS shortcut (`fn`, `⌥ Space`, `⌃ Space`), select it in the menu bar and grant **Accessibility** permission.

### WeType (legacy compatibility mode only)

1. In WeType's voice input settings, set **Start Voice Input** (启动语音输入) to **Left Option + Left Command** and select `BlackHole 2ch`. Enable global shortcuts if you want to start dictation while another input method is selected.
2. In BeanMic's **Button Binding** menu, choose **左 ⌥ + 左 ⌘（语音输入）** and grant BeanMic Accessibility permission.
3. With the recorder connected and idle, focus a text field. Press the button once to start dictation and again to finish. WeType inserts the text. BeanMic never presses Return. The menu bar's start and stop controls work the same way.

This mode disables keyboard `fn` sync. Reconnecting to an ongoing recording does not start a new dictation. On macOS 14.2 and later, BeanMic checks WeType's microphone activity to avoid toggling dictation twice. If the status is unavailable, use the recorder for both presses.

## Firmware Requiring Binding-Key Auth (e.g. Feishu Edition `05.00`)

Newer auth-gated firmware (such as Feishu edition `05.00`) returns `0xFF` to `1A/07` (live stream) and `1B/0E` (file list) unless the host authenticates with `0B/8B` on each connection.

- **Unchanged legacy path**: If no credentials file is present, BeanMic sends no auth frames and behaves exactly as before on `04.82` / `04.92`.
- **External credentials only**: BeanMic intentionally does **not** perform bind/unbind (`0B/87`). You must obtain `d3200-auth.json` externally (for example, using the CLI in [imraywang/openbean#3](https://github.com/imraywang/openbean/pull/3)) and store it with `chmod 600`.
- **Search order** (first existing file wins):
  1. `$BEANMIC_AUTH_FILE` (if set)
  2. `~/.local/share/beanmic/d3200-auth.json`
  3. `~/Library/Application Support/openbean/d3200-auth.json`
- **Format**:
  ```json
  {"accountId": "<account-id>", "bindingKeyHex": "<64-hex-chars>"}
  ```
  (An optional `"email"` field triggers `0B/03` before `0B/8B` when present.)
- **Unbinding risks**: Only an unbound recorder accepts a new bind. Unbinding in the official soundcore / Feishu app can **erase existing recordings on the device**, and binding the recorder back to the official app later invalidates the Mac-side key.

## Known Limitations

- The D3200 only streams live audio while recording; when stopped, `BlackHole 2ch` outputs silence.
- Physical button press-to-stream has ~0.5–1 s hardware startup latency (why Always-On Mic Mode is recommended when working at your desk).
- Avoid updating official recorder firmware prematurely — newer firmware may alter BLE handshake/auth frames.

## Acknowledgements

- Built on top of **OpenBeanKit** from [imraywang/openbean](https://github.com/imraywang/openbean) (Apache-2.0), with `0B/8B` binding-key authentication adapted from [@verkyyi](https://github.com/verkyyi)'s contribution in [imraywang/openbean#3](https://github.com/imraywang/openbean/pull/3).
- BLE protocol reverse-engineering community notes from [tacshi/Soundcore](https://github.com/tacshi/Soundcore).

## License

[Apache License 2.0](LICENSE) — see [NOTICE](NOTICE) for third-party attributions and disclaimers.
