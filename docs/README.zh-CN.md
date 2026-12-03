# Windows 应用代理启动器

[English](../README.md) · [详细排错](TROUBLESHOOTING.md)

这个项目给 **ChatGPT 桌面端（Codex）** 和 **Google Antigravity** 建一个带原应用图标的快捷方式。双击时把你已经在用的本地 HTTP 代理传给该应用进程，不改 Windows 系统代理，不改应用配置，不需要管理员权限。

## 适合哪些情况？

一次实际排查中，Antigravity 浏览器授权能走通，但桌面端交换授权码超时；ChatGPT 普通聊天正常，但 Remote 要么启用失败，要么取不到配对码。切换代理的网卡模式会改变症状；分别给两个应用临时指定进程级代理后，Antigravity 通过了授权码交换，ChatGPT Remote 完成了配对。这只是一个成功案例，不代表两款产品的故障原因必定相同，也不保证所有版本都适用。

| 现象 | 该查哪里 |
| --- | --- |
| Antigravity 交换授权码时超时 | 先测桌面端能否经现有代理连到 Google 登录接口 |
| 浏览器授权成功，Antigravity 说账号或地区不符合资格 | 查 Google 官方资格要求；不是靠启动器解决的 |
| Remote 二维码未生成 | 查 Windows 桌面端连接，再试进程级代理 |
| 二维码出来，手机扫码后才超时 | 核对手机和桌面端是同一账号及工作区，用新二维码 |
| 手机 Remote 成功，但 Dot 的「允许访问」是灰色 | Dot 本机权限单独授权，手机配对不会自动开启 |

## 安装

先解压项目，在项目目录打开 **Windows PowerShell**。确认你的本地代理客户端已连接，找到它的 **HTTP 或混合代理端口**。下面的 10090 是示例，按实际端口修改。建议先关闭代理客户端的网卡模式做对照。

~~~powershell
.\Install-Launchers.ps1 -App ChatGPT -Proxy 'http://127.0.0.1:10090'
.\Install-Launchers.ps1 -App Antigravity -Proxy 'http://127.0.0.1:10090' -Executable 'C:\Path\To\Antigravity.exe'
~~~

Antigravity 的路径可从任务管理器右键应用 →「打开文件所在的位置」取得。选真正安装的 exe，而不是安装包。ChatGPT 的 OpenAI.Codex 应用包默认自动找；其他布局可用 -Executable 显式指定。如果 PowerShell 阻止刚下载的脚本，先阅读[英文首页中的脚本策略一节](../README.md#install-a-shortcut)，不需要关闭执行策略。

创建后，先**完全退出旧的应用及托盘进程**，再点桌面上对应的 **(Local Proxy)** 快捷方式。更新端口时重跑安装命令；卸载时删除生成的快捷方式和 **%LOCALAPPDATA%\WindowsAppProxyLauncher** 文件夹。它不会影响用原图标启动的应用。

这个项目不安装代理、不处理密码或二维码，也不绕过账号、地区或组织权限限制。请勿在公开 Issue 贴完整日志、回调网址、配对码、订阅链接或账号信息。
