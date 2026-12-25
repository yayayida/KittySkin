# 🎀 KittySkin

- 仅支持 Apple 芯片 Mac，最低系统版本为 macOS 13。安装 DMG 无需编译工具。
- 适配目标为 `/Applications/ChatGPT.app`（`com.openai.codex`，参照版本 26.1218.51550）。
- 单击 KittySkin 直达聊天，按住 ⌥ Option 打开调色面板。也可以在终端运行 `/Applications/KittySkin.app/Contents/MacOS/KittySkin --settings`。
- ChatGPT 已经打开时，单击只会唤回窗口。若上次从原版启动，请先按 ⌘Q 退出，再打开 KittySkin。
- 每款主题单独保存深浅色设置。「恢复默认」只重置当前外观。
- 启动器通过本地调试管道加载样式，不修改官方应用，不开放网络端口。使用时请勿强退 KittySkin。
- 使用语音输入时，macOS 可能以 KittySkin 的名义请求[麦克风权限](../README.md#麦克风权限)。KittySkin 本身不录音。
- [首次打开被拦截？](../README.md#首次打开被拦截) 若版本不兼容，请直接打开原版。预览使用模拟对话。

## 从源码构建

需要 Apple 命令行工具。缺少时运行 `xcode-select --install`。

- `./build.command` 生成 `build/KittySkin.app`。
- `./build.command --local-icon` 在本机使用已安装的 ChatGPT 图标。
- `./package.sh` 生成 DMG 和 SHA-256 校验文件。
- 修改 [themes.json](../src/themes.json) 后，运行 `python3 preview/render.py` 更新预览，运行 `./tests/run.sh` 测试。
