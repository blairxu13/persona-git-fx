# Persona Git FX

在本地 Windows 或 macOS 的 VS Code 安装 persona-git-fx-0.2.1.vsix。需要 VS Code 1.85 以上、Git 和一个受信任的本地 Git 仓库。

1. 在命令面板选择 Extensions: Install from VSIX，打开安装包。
2. 打开本地 Git 仓库。在命令面板运行 Persona Git FX: Open Terminal。
3. 等到终端显示 Persona ready，输入 git status 即可预览。

| 操作 | 动画 |
| --- | --- |
| git status | 暴击斜切 |
| git add . | 雨宫眼睛。单独输入 git add 也会暂存当前目录的改动。 |
| git commit -m "first mission" | 创建提交后显示能力提升。先修改文件并暂存。 |
| git switch -c my-feature | 切换分支后显示好感度音符。切换到已有分支可用 git switch 分支名。 |

Windows 使用 Windows PowerShell 与 WPF。macOS 使用专用 zsh 会话及系统自带的 osascript 和 AppKit，动画居中显示在鼠标所在屏幕上。录制时请先用整个显示器捕获试录 git status。运行 git --version 可以检查本机 Git。

扩展通过专用终端接收命令。VS Code 源代码管理按钮独立执行 Git。仓库中保留了早期 Windows 演示的工作区配置。

## 打包

npx @vscode/vsce package --no-dependencies --allow-missing-repository --skip-license

四组动画来自本项目提供的视频，公开再分发前须确认素材授权或替换素材。
