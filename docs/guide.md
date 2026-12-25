# 🎀 KittySkin

- 仅支持 Apple 芯片 Mac，最低系统版本为 macOS 13。安装 DMG 无需编译工具。
- 适配目标为 `/Applications/ChatGPT.app`（`com.openai.codex`，参照版本 26.1218.51550）。
- 每款主题单独保存深浅色设置。「恢复默认」只重置当前外观。
- 启动器通过本地调试管道加载样式，不修改官方应用，不开放网络端口。使用时请勿强退 KittySkin。
- [首次打开被拦截？](../README.md#首次打开被拦截) 若版本不兼容，请直接打开原版。预览使用模拟对话。

## 从源码构建

需要 Apple 命令行工具。缺少时运行 `xcode-select --install`。

- `./build.command` 生成 `build/KittySkin.app`。
- `./package.sh` 生成 DMG 和 SHA-256 校验文件。
- 修改 [themes.json](../src/themes.json) 后，运行 `python3 preview/render.py` 更新预览，运行 `./tests/run.sh` 测试。
