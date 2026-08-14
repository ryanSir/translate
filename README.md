# Eureka 翻译（macOS）

一个轻量的 macOS 常驻取词翻译工具。选中其他应用中的单词或句子后，浮窗会自动调用 OpenAI-compatible LLM 网关显示翻译。

## 系统要求

- macOS 14 或更高版本（Apple Silicon）
- 首次自动取词需要授予“系统设置 → 隐私与安全性 → 辅助功能”权限
- 可访问的 OpenAI-compatible `/chat/completions` 网关、模型名和 API Key

## 配置与使用

1. 打开应用，在菜单栏的翻译图标中选择“设置…”。
2. Base URL 默认是 `http://rd-gateway.patsnap.info/v1`，模型默认是 `gpt-5.2`。填写 API Key，目标语言默认“简体中文”。
3. 点击“保存并测试”。按产品要求，API Key 以明文保存在应用的本机偏好设置中，不使用 macOS 钥匙串，因此不会出现钥匙串授权弹窗。
4. 点击浮窗中的“开启取词权限”，在系统设置中允许 `EurekaTranslator`。
5. 在任意支持 Accessibility 选中文本属性的应用里选中文字。稳定约半秒后会自动翻译。

请先将应用拖入 `/Applications` 再授予辅助功能权限，不要直接长期运行 DMG 中的副本。若安装后误点 DMG 中的应用，它会自动切换到 Applications 里的已安装版本，避免 macOS 把两个副本识别为不同的授权对象。

若目标应用不提供选中文本，可复制文字后从菜单栏选择“翻译剪贴板”，或直接在浮窗中输入并按 `⌘ Return`。

关闭主翻译窗口的红色按钮或右上角 X 会退出整个应用进程，同时停止自动取词；关闭设置窗口不会退出主应用。

> 默认网关是 HTTP。HTTP 无法保护传输中的 API Key 和待翻译文本，生产使用应由网关提供 HTTPS 地址。

## 本地开发

```bash
swift test
swift run EurekaTranslator
```

## 构建应用和 DMG

```bash
./scripts/build_app.sh
./scripts/package_dmg.sh
```

产物：

- `build/EurekaTranslator.app`
- `build/EurekaTranslator-1.0.2.dmg`

脚本使用 Swift Package、Command Line Tools 和 `hdiutil`，不依赖完整 Xcode。构建会执行 ad-hoc 签名，适合本机开发验证。

## 正式分发

当前 DMG 不是经过 Apple 公证的公开发行包。对外分发前，应在持有 Apple Developer ID Application 证书的构建机上：

1. 使用 hardened runtime 和正式证书签名应用内所有可执行内容；
2. 重新生成 DMG 并签名；
3. 使用 `xcrun notarytool submit --wait` 提交公证；
4. 使用 `xcrun stapler staple` 将票据附加到 `.app` 和 `.dmg`；
5. 在一台干净的 macOS 机器上验证 Gatekeeper。

## 隐私边界

- 应用仅在用户授予辅助功能权限后读取当前选中文字。
- 自动取词不会为了读取文字而覆盖剪贴板。
- 原文会发送到用户配置的 LLM 网关；应用不提供额外云端存储。
- API Key 不进入源码、日志或应用包，但会以明文保存在本机应用偏好设置中。
- 翻译历史仅存在于当前浮窗内，退出后不持久化。
