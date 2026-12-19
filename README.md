# 碰个骰

每台手机一个五骰骰盅。面对面叫点和判断输赢，设备之间不交换数据。无账号、无后台服务、无统计脚本。

[打开网页版](https://sanliu1024.github.io/dice-cup/) · [下载安卓 APK](https://sanliu1024.github.io/dice-cup/dice-cup.apk)

## 使用

1. 点「摇骰子」。设置中可以开启本次使用期间的摇动感应，需设备和浏览器允许。
2. 按住「按住看骰」，松手或移出按钮即盖住。开盅之前不能重新掷骰。
3. 大家依次叫点，有人喊开时点「开盅」并确认。亮骰后点「下一局」。
4. iPhone 可在 Safari 的分享菜单中添加到主屏幕。首次联网打开并完成资源缓存后可离线使用，清理浏览器存储会清除缓存和本局记录。

## 工程

- `web/` 为 Android 与浏览器共用的界面、掷骰逻辑及离线缓存。
- `android/app/src/main/` 为 Android 8.0 及以上的离线容器。使用系统 WebView，建议更新到最新版本。只声明振动权限。
- `tests/` 含点数分布、存档校验、手机触控和多尺寸测试。
- `scripts/build.ps1` 直接调用 Android SDK 的编译、对齐、签名和验证工具。
- `dist/` 为本地产物，`build/` 和 `.tools/` 分别存放临时文件与本地工具，均不提交。

## 验证与构建

安装 Node.js 22+、Chrome，运行 `npm ci`、`npm test` 和 `npm run test:mobile`。用 `node tests/mobile.cjs https://sanliu1024.github.io/dice-cup/` 验证发布站点。

Windows PowerShell 7.4+ 下配置 JAVA_HOME 指向 JDK 17，ANDROID_HOME 指向含 API 35、Build Tools 35.0.0 的 Android SDK。运行 `./scripts/build.ps1`。本机也可使用 JDK 8 和 Google Maven 的 R8 3.0.73，通过 -D8 指定 jar 路径。

首次构建生成本机签名。将 `.tools/release.jks` 与 `.tools/key.txt` 分别安全备份，更新版本应沿用原签名。不要将它们提交或放入公开目录。

发布前递增清单版本与 web/sw.js 缓存版本，运行测试后重新编译。公开仓库 sanliu1024/dice-cup 仅同步 web 目录内容和 dist/dice-cup.apk。发布后核对线上 APK 的 SHA-256。

## 边界

使用 Web Crypto 均匀抽样，每颗骰子独立。当前局只存于本设备。禁用本地存储、跨浏览器、清理数据或多标签页操作会影响恢复。本工具用于朋友聚会，不提供联网裁判或防篡改保证。
