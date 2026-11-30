# 车机音频与起播诊断

在「资料库 → 设置 → 播放设置」可开启「允许立体声空间化」。关闭时使用 AVFoundation 的默认格式策略。开启时，iMusic 为 `AVPlayerItem` 额外允许系统对单声道和立体声素材处理。是否处理取决于系统、用户的系统偏好、素材和当前输出。这个设置适用于已下载文件与在线资源，包括 HLS 变体或音轨切换。 [AVPlayerItem 空间化格式](https://developer.apple.com/documentation/avfoundation/avplayeritem/allowedaudiospatializationformats)

「当前输出的空间化能力」显示 iOS 从当前输出端口报告的能力及用户许可状态。播放内容是否经过空间处理、实际编码、Dolby Atmos 与车机最终渲染仍需各自验证。普通蓝牙 A2DP 是立体声输出，iMusic 继续用系统选择路由。只有路由和系统允许时，兼容设备才能使用这项空间化。 [系统路由空间能力](https://developer.apple.com/documentation/avfaudio/avaudiosessionportdescription/isspatialaudioenabled) · [Apple A2DP 说明](https://developer.apple.com/documentation/avfaudio/avaudiosession/categoryoptions-swift.struct/allowbluetootha2dp)

现有文件音轨上的频谱与 EQ 共用 PCM tap。iMusic 未给 tap 指定双声道格式或改写音轨选择，Apple 公开资料也未说明该用法必然禁用原生空间化，因此保留原处理链。iOS 27 另提供 HLS 音轨混合后的 tap API。本设置使用播放器项的格式策略，不依赖 HLS 是否能挂上原来的文件音轨 tap。实车如需隔离影响，可用固定音量和同一素材比较 EQ 开关前后的输出。 [Apple 音频混合接口](https://developer.apple.com/documentation/avfoundation/avplayeritem/audiomix) · [Apple HLS 2026 更新](https://developer.apple.com/streaming/Whats-new-HLS.pdf)

在 Console 的 Info 日志下按 `com.jiajia2222.imusic.ios` 和 `PlaybackDiagnostics` 过滤。日志留在系统统一日志，`attempt` 是进程内递增的起播序号，`elapsed_ms` 从播放器收到播放请求时计算。

| 事件 | 含义 |
| --- | --- |
| `playback_requested` | 播放器进入选曲或恢复流程，切歌也会开始一次新记录 |
| `source_ready` | 已定位本地文件、解析出在线资源或复用当前播放项 |
| `player_play_requested` | 会话激活后即将调用 `AVPlayer.play()` |
| `player_waiting` | 若观察到等待，记录首个等待状态和系统报告的原因 |
| `player_playing` | 当前播放项进入 `.playing`，并记录输出端口类型、输出声道数、路由空间化报告及系统估算输出延迟 |

若模拟器已启动，可用以下命令看同一类日志，把 `SIMULATOR_UDID` 换成测试模拟器 ID。

```sh
xcrun simctl spawn SIMULATOR_UDID log stream --level info \
  --predicate 'subsystem == "com.jiajia2222.imusic.ios" AND category == "PlaybackDiagnostics"'
```

日志字段限于流程与系统路由属性。输出延迟估计描述当前会话，车机实际首声需用同一时间轴上的外部录音测量。分析已观察到的三四秒延迟时，分别量播放请求到 `.playing` 和 `.playing` 到车机首声，后者还可能包含素材片头静音及车机处理。 [Apple 播放器时钟状态](https://developer.apple.com/documentation/avfoundation/avplayer/timecontrolstatus-swift.property) · [Apple 输出延迟](https://developer.apple.com/documentation/avfaudio/avaudiosession/outputlatency)
