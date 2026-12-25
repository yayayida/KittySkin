# 🎀 KittySkin

- 缺少编译工具时，在终端运行 `xcode-select --install`。
- 先选主题，再调气泡颜色。点「恢复默认」回到蓝莓酸奶。
- 预览页仅供试色。启动器会记住上次保存的设置，字体跟随 ChatGPT。
- 参照版本为 26.1218.51550，应用标识为 `com.openai.codex`。预览使用模拟对话，尚未实测新版在真实聊天中的效果。
- 启动器不改写官方应用，不开放网络调试端口。若签名检查失败或样式异常，请用原版。

## 开发

在 [themes.json](../src/themes.json) 调色。运行 `python3 preview/render.py` 更新预览，运行 `./tests/run.sh` 构建并测试。
