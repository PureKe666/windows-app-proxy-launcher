# Windows App Proxy Launcher

English | [简体中文](docs/README.zh-CN.md) | [Troubleshooting](docs/TROUBLESHOOTING.md)

Launch the **ChatGPT desktop app (Codex)** or **Google Antigravity** through an HTTP proxy that is already running on your Windows PC. This creates a desktop shortcut with the app's icon. The proxy settings apply only to the launched app and processes that inherit its environment. It does not install a proxy companion, request administrator access, change Windows proxy settings, or edit either app's configuration.

This is an **unofficial, opt-in workaround**, not a universal fix. A manual per-process proxy launch resolved the transport timeout in one real Windows setup for both apps. The packaged installer was not end-to-end tested against live vendor apps during preparation.

## When to try it

- Antigravity's browser login opens, but its desktop client times out while exchanging the authorization code.
- ChatGPT/Codex Remote Control fails to enable, or the Windows app cannot obtain a pairing QR code, while ordinary chat still works.
- A request through your local proxy works, but the desktop application behaves differently.

If Antigravity says the account or location is **ineligible after authorization succeeds**, this launcher does not change eligibility. If phone pairing succeeds, it still does **not** grant a Dot access to the computer.

## Install a shortcut

1. Download or clone this repository. If you downloaded a ZIP, extract it first. Open **Windows PowerShell** at the extracted repo folder.
2. Start your trusted local proxy and confirm it provides an **HTTP or mixed** port. Replace the example port below with yours. If virtual-adapter/TUN mode is the variable you are testing, compare with it off first.
3. Run the command for one app or both:

~~~powershell
.\Install-Launchers.ps1 -App ChatGPT -Proxy 'http://127.0.0.1:10090'
.\Install-Launchers.ps1 -App Antigravity -Proxy 'http://127.0.0.1:10090' -Executable 'C:\Path\To\Antigravity.exe'
~~~

For Antigravity, use the **installed** executable. With the app open, use Task Manager → right-click the Antigravity process → **Open file location**. For the ChatGPT app installed as the OpenAI.Codex package, the script discovers the executable at launch so app updates do not require editing a pinned path. Use -Executable if your ChatGPT installation uses a different layout.

If Windows blocks a downloaded script under RemoteSigned, inspect the source first and follow your organization’s policy. On a personally managed PC, if you trust this checkout, you can unblock these three reviewed files individually before installing:

~~~powershell
Unblock-File -LiteralPath '.\Install-Launchers.ps1'
Unblock-File -LiteralPath '.\src\Common.ps1'
Unblock-File -LiteralPath '.\src\Launch-App.ps1'
~~~

The launcher never changes execution policy. If policy disallows it, ask your administrator rather than bypassing that policy.

## Use, update, or remove

- Fully exit the original app, including its tray instance if present. Double-click **ChatGPT (Local Proxy)** or **Antigravity (Local Proxy)** on the desktop. Launching from the original icon does not apply these settings.
- For ChatGPT/Codex, return to Remote in the new window. Use the **new** QR code with your own phone, under the same ChatGPT account and workspace. Do not share the QR code.
- To change the port, re-run the installer with the new value. When an app update changes its icon path, re-running the installer also refreshes the icon.
- To uninstall, close the apps, delete only the generated **(Local Proxy)** shortcuts, and remove the folder **%LOCALAPPDATA%\WindowsAppProxyLauncher**. The regular applications are untouched.

## Checks and references

Run the smoke checks with **powershell -NoProfile -File .\tests\Smoke.ps1**. They cover PowerShell parsing, configuration validation, and child-process environment construction. The Windows GitHub Actions workflow runs the same checks on pushes and pull requests. These checks do not perform sign-in, contact vendor services, or test real authorization and pairing.

- [OpenAI network recommendations](https://help.openai.com/en/articles/9247338)
- [Codex Remote configuration and troubleshooting](https://learn.chatgpt.com/docs/remote-connections)
- [Windows per-process proxy reports in openai/codex](https://github.com/openai/codex/issues/29958) and [a case where this workaround alone was insufficient](https://github.com/openai/codex/issues/38768)
- [Google Antigravity FAQ and availability](https://antigravity.google/docs/faq)

[MIT license](LICENSE). ChatGPT, Codex, and Antigravity are names of their respective products. No affiliation or endorsement is implied.
