# Troubleshooting

## 1. Separate direct TCP from the proxy path

Use your existing, trusted local HTTP proxy. Replace the example port. Do not paste authorization codes or cookies into these commands.

~~~powershell
Test-NetConnection oauth2.googleapis.com -Port 443
curl.exe -x http://127.0.0.1:10090 --max-time 15 -sS -o NUL -w "HTTP %{http_code}\n" https://oauth2.googleapis.com/token
~~~

The first command measures a TCP connection without asking an HTTP proxy to forward it. A VPN or virtual adapter can still route that connection. The second explicitly tests HTTPS through the configured local HTTP proxy. A normal endpoint response such as 404/405 can be expected for a bare GET and is evidence of reachability, not account eligibility. A proxy-generated error is not proof of reaching the endpoint. HTTP 000 means no HTTP response was received; curl error 35 indicates a TLS handshake problem. Do not disable TLS verification.

Test one change at a time: same network and node, compare virtual adapter on/off; then compare ordinary launch with the shortcut. Record the result without exposing a public IP, account, or URL containing tokens.

## 2. Antigravity: identify which stage failed

- **Authorization-code exchange timed out:** inspect the proxy path first. Do a fresh login attempt, not a reload of a previous callback.
- **Browser shows success, app says ineligible:** the transport error is no longer the immediate blocker. Check the [official Antigravity FAQ](https://antigravity.google/docs/faq) and [Google Terms page](https://policies.google.com/terms) with the same account. Correct the associated region only if it is genuinely wrong. No payment profile changes are required to run this launcher.

## 3. ChatGPT/Codex: distinguish QR creation, phone pairing, and Dot authorization

1. **Windows cannot generate a pairing QR:** note the exact desktop error, app version and whether opening via the launcher changes it. An ordinary chat working does not establish that Remote's connection works. Check [the official network guidance](https://help.openai.com/en/articles/9247338) before asking a network administrator about a managed proxy.
2. **QR appears, then the phone times out:** use a fresh code with the same ChatGPT account and workspace. Keep the desktop app open, online and awake. See the [Remote guide](https://learn.chatgpt.com/docs/remote-connections).
3. **A Dot still shows no access:** this is a separate permission. On the host, use the Dot's **Devices / Computers** section and authorize **This computer**, if available. If disabled, check the applicable workspace policy or report the exact UI state. A terminal test is not evidence that this permission has been granted.

## 4. Launch troubleshooting

- **Launcher asks you to quit the app:** close its windows and exit the app from its tray icon, if shown. Do not force-stop an app with unsaved work.
- **Executable not found:** re-run the installer with the app's actual installed exe. For ChatGPT this is typically discovered from the OpenAI.Codex AppX package.
- **Still times out:** reverting is as simple as starting with the original shortcut after fully closing the proxied instance. The workaround applies only to software that honors the environment variables. It does not force all app traffic through the proxy.
- **Report safely:** include Windows/app versions, exact short error, whether QR generation or pairing failed, and a minimal reproduction. Do not post session data, QR codes, credentials, raw logs, subscription URLs, or unsanitized screenshots.
