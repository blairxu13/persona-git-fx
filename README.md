# Persona Git FX

在 Windows 上用 VS Code 打开这个文件夹，新建一个内置终端。看到 Persona ready 后输入 git status 即可预览。需要 Git for Windows 和 Windows PowerShell。首次打开时，VS Code 可能会询问是否信任此工作区，请先查看 .vscode/settings.json 与 .fx/Start.ps1。

| 操作 | 动画 |
| --- | --- |
| git status | 暴击斜切 |
| git add . | 雨宫眼睛。在此终端输入 git add 也会暂存当前目录的改动。 |
| git commit -m "first mission" | 成功创建提交后显示能力提升。先修改 hello.txt 并暂存。 |
| git switch -c my-feature | 切换分支后显示好感度音符。已有分支可直接用 git switch 分支名。 |

当前版本使用 PowerShell 包装 git.exe，在前台窗口上用 WPF 播放透明 PNG 序列。动画最大宽度为 630 像素。VS Code 源代码管理面板的按钮独立执行 Git，只有配置了此脚本的 PowerShell 命令行会触发动画。

## 素材

四组动画基于项目提供的 Persona 5 相关视频。第三方画面的再分发授权尚未核实，公开发布前应确认授权或替换为可分发的素材。

## 安装 VS Code 扩展

本地 Windows 版 VS Code 中运行命令 Extensions: Install from VSIX，选择 persona-git-fx-0.1.0.vsix。打开受信任的本地 Git 仓库，按 Ctrl+Shift+P，运行 Persona Git FX: Open Terminal，然后输入 git status。扩展终端可用于其他项目。在该终端输入 git add 会暂存当前目录下的全部改动。每次打开新的项目都可以通过同一命令启动终端。

打包命令：npx @vscode/vsce package --no-dependencies --allow-missing-repository --skip-license
