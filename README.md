# OUM 自动调音增强（oum-AutoTuning）

> **OUM = OpenUtau Mobile**。本仓库是 [OpenUtau Mobile 1.1.7](https://github.com/vocoder712/OpenUtauMobile) 的源码补丁，
> 在原版基础上加入自动调音、表情曲线、人声分离与日文填词。不是独立软件，也不修改原项目的其他功能。

---

## 这是什么

OpenUtau Mobile 本身没有调音面板，也没有插件接口能挂调音功能（插件只认 UTAU 的 exe，Android 跑不了；
`Plugins/` 只扫音素器 DLL）。所以这里的做法是**改 App 本体**：打一个补丁，重新编译，得到一个带调音的版本。

生成的数据都是工程里真实的 `UNote.pitch`、`UNote.vibrato`、表情曲线和音符表情，
保存成 `.ustx` 后导回桌面版 OpenUtau 可以继续逐点编辑，撤销、重做都正常。

## 功能

### 调音 / 自动音高

- 钢琴卷帘工具栏多一个 **「调音」** 按钮
- 滑音：长度、提前量、起音下探、过冲、随机音准
- 颤音：长度、周期、深度、淡入、淡出、相位、漂移、音量联动
- 表情：面板列出工程里注册的**全部表情**（dyn / genc / brec / tenc / voic / vel / norm / lpf …），
  曲线类写进对应表情车道，数值类写到音符
- 18 个内置预设（自然、标准、强颤音、电音、古风、朗读、明亮少女、低沉大叔、气声耳语、摇滚爆发、
  怒音、哭腔、温柔、低语旁白、模仿真人、呼吸拉满、播报腔、戏剧腔）
- 预设只改自己写到的参数，支持 **叠加**：勾选多个预设依次应用
- 作用范围可选「全部音符 / 仅选中」
- 参数记忆**按工程文件隔离**，换文件不会串
- 一键 **重置**：滑音、颤音、表情全部回默认
- **清除**：音高锚点复位、颤音关掉、表情恢复默认，等于回到没调教的状态
- 三个独立开关：写入音高 / 启用颤音 / 同时写入表情

### 人声 / 伴奏分离

- 选中音频分片 → 工具栏 **「分离」**
- 可选 Spleeter（快）或 UVR（质量更好），两个模型都装了会弹选择
- 输出 `…_人声.wav` / `…_伴奏.wav`，自动加成两条音频分片
- 人声分片选中后点原来的 **「干声转换」**（需要 some 模型），音符就自动画好

### 按顺序填歌词

- 调音面板「高级」区 → **「按顺序填歌词」**
- 输入日文假名，自动按音切分并转罗马音（きみのこえ → ki mi no ko e）
- 也支持直接输入空格分隔的罗马音

## 与原版的差异（文件级）

新增：

| 文件 | 作用 |
| --- | --- |
| `OpenUtauMobile/Utils/AutoTune/AutoTuneEngine.cs` | 音高 / 颤音 / 表情 / 清除的算法与命令 |
| `OpenUtauMobile/Utils/AutoTune/AutoTunePresets.cs` | 18 个内置预设（部分参数，可叠加） |
| `OpenUtauMobile/Utils/AutoTune/AutoTunePresetStore.cs` | 读取 `.oudep` 预设包 |
| `OpenUtauMobile/Utils/AutoTune/KanaLyrics.cs` | 假名 → 按音切分的罗马音 |
| `OpenUtauMobile/Utils/Separation/SourceSeparator.cs` | STFT / iSTFT + Spleeter / UVR 分离 |
| `OpenUtauMobile/Views/AutoTunePage.cs` | 调音面板 |
| `OpenUtauMobile/Views/PresetStackPage.cs` | 叠加预设的多选页 |
| `OpenUtauMobile/Views/LyricFillPage.cs` | 填歌词页 |

修改：

| 文件 | 改动 |
| --- | --- |
| `OpenUtauMobile/Views/EditPage.xaml` | 工具栏加「调音」「分离」按钮 |
| `OpenUtauMobile/Views/EditPage.xaml.cs` | 打开调音面板、传选中音符、分离处理 |

基线提交：`17a86f602e054c345841684224903004eff1f536`（1.1.7）。

## 编译

补丁只是源码，必须用电脑或云端编译一次：

```bash
git clone https://github.com/vocoder712/OpenUtauMobile.git
cd OpenUtauMobile
git checkout 17a86f602e054c345841684224903004eff1f536
git apply /path/to/autotune.patch
dotnet workload install maui-android
dotnet publish OpenUtauMobile/OpenUtauMobile.csproj \
  -f net9.0-android -c Release -r android-arm64 \
  -p:AndroidPackageFormat=apk -p:AndroidKeyStore=false
```

或用 GitHub Actions：把 `autotune.patch` 放仓库根目录，工作流放 `.github/workflows/`，手动跑一次。

> **必须用 Release 编译。** Debug 是「快速部署」包，程序集不打进 APK，单独安装会秒闪退。
> 装之前先卸载原版（包名相同、签名不同会提示「应用未安装」）。

## 依赖包（不放进 APK）

| 包 | 大小 | 用途 |
| --- | --- | --- |
| `some-0.0.1.oudep` | 471 MB | 干声转换（音频 → 音符） |
| `spleeter.oudep` | 35 MB | 快速分离 |
| `uvr-mdx.oudep` | 27 MB | 高质量分离 |
| `autotune-presets.oudep` | 1.8 KB | 追加 4 个调音预设 |

安装：首页 → 歌手管理 → 右上角扩展图标 → 依赖管理 → 右下角 + → 选 `.oudep`。

`some` 模型可从 [xunmengshe/OpenUtau releases](https://github.com/xunmengshe/OpenUtau/releases/tag/0.0.0.0) 获取；
另外两个与预设包见本仓库 Releases。

## 使用流程

1. **调音**：打开工程 → 框选音符（不选=整个分片）→ 「调音」→ 选预设或拖滑块 → 「应用自动音高」
2. **分离转谱**：导入整首歌 → 选中音频分片 → 「分离」→ 选中人声那条 → 「干声转换」
3. **填词**：调音面板 → 「按顺序填歌词」→ 输入假名或罗马音 → 「按顺序填入」

## 已知限制

- 只处理音高、颤音、表情，不改音素切分、不改渲染器
- 曲线类表情会覆盖所选范围内原有曲线点（区间外保留，可撤销）
- 分离在手机上跑：一首 3 分钟的歌大约几十秒（Spleeter）到几分钟（UVR）
- 分离的 wav 写在工程同目录的 `Separated/`
- 补丁基于 1.1.7 的 master，V2 的 dev 分支结构不同，不要打上去

## 许可与署名

本项目基于 [OpenUtau Mobile](https://github.com/vocoder712/OpenUtauMobile)，原项目采用 **Apache License 2.0**。

- 你可以修改、商用、再发布，但请保留原 `LICENSE.txt` 与版权声明
- 请标注「基于 vocoder712/OpenUtauMobile 修改」，并说明改了哪些文件（见上文）
- 不要用原作者名义宣传，也不要让这个分支看起来像官方版本
- 声库、SOME / Spleeter / UVR 模型各有自己的授权，不在本项目范围内

## 开发说明

本项目的补丁代码、分离模块、内置预设和文档由 **DeepSeek Harness（DSH）** 辅助完成：

- 算法原型与参数核对在 DSH 的本地终端里做（Python + onnxruntime 跑真模型，26 秒音频 1.2 秒、残差 0.0086）
- C# 代码逐文件编译检查（.NET 9 + 替身控件）
- 界面与流程用 DSH 的手机端工具（剪贴板、屏幕读取）核对

用到的第三方组件：

| 组件 | 用途 | 许可 |
| --- | --- | --- |
| [OpenUtau](https://github.com/stakira/OpenUtau) / [OpenUtau Mobile](https://github.com/vocoder712/OpenUtauMobile) | 本体 | Apache-2.0 |
| [SOME](https://github.com/openvpi/SOME) | 干声转音符模型 | MIT |
| [Spleeter](https://github.com/deezer/spleeter) | 分离模型 | MIT |
| [sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx) | 分离模型的 ONNX 转换与参考实现 | Apache-2.0 |
| UVR MDX | 分离模型（备选） | 以原发布页为准 |
| [WanaKana-net](https://github.com/ConcreteMC/WanaKana-net) | 假名 / 罗马音 | MIT |

## 致谢

- **DeepSeek Harness（DSH）** —— 本次开发的编码、验证与文档协助
- [OpenUtau](https://github.com/stakira/OpenUtau) 与 [OpenUtau Mobile](https://github.com/vocoder712/OpenUtauMobile)
- [sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx)（分离模型的 ONNX 转换与参考实现）
- [Spleeter](https://github.com/deezer/spleeter)（Deezer）
- [SOME](https://github.com/openvpi/SOME)（Team OpenVPI）
- [WanaKana-net](https://github.com/ConcreteMC/WanaKana-net)（假名 / 罗马音转换）
