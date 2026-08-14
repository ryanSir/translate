## Context

工程从空目录开始，需要交付一个低干扰的原生 macOS 取词翻译 MVP。用户提供了 OpenAI-compatible 企业网关 Base URL，但 API Key 和具体模型由最终用户配置。当前开发机仅安装 Apple Command Line Tools，不能依赖 `.xcodeproj` 或 `xcodebuild` 完成打包。

## Goals / Non-Goals

**Goals:**

- 用原生 SwiftUI/AppKit 实现菜单栏应用和始终置顶的紧凑浮窗。
- 在获得辅助功能授权后，自动读取其他应用当前选中文本并去抖翻译。
- 通过 `/chat/completions` 调用可配置的 OpenAI-compatible LLM。
- 按用户要求将 API Key 存入普通应用偏好设置，避免钥匙串授权弹窗，并提供清晰的配置、加载及错误状态。
- 用可复现脚本生成 `.app` 与 `.dmg`。

**Non-Goals:**

- OCR、截图翻译、文档翻译、账户同步和翻译历史云同步。
- 绕过 macOS 隐私权限读取内容。
- 内置或硬编码企业网关凭据。
- 在没有 Apple Developer 身份的情况下完成 Developer ID 签名、公证或 Mac App Store 分发。

## Decisions

1. **原生 SwiftUI + AppKit，最低 macOS 14。** SwiftUI 负责视图，`NSPanel` 提供无激活、可置顶浮窗，AppKit/ApplicationServices 负责菜单栏与 Accessibility。相较 Electron/Tauri，原生方案产物更小，且调用系统辅助功能 API 更直接。
2. **Accessibility 优先，剪贴板兼容回退。** 每 450ms 查询系统焦点元素的 `kAXSelectedTextAttribute`，文本稳定后触发翻译。对于 Electron、浏览器或自绘文本区域等不暴露该属性的应用，在全局鼠标松开后临时发送复制快捷键，读取选中文本并恢复原剪贴板的全部可用表示；无权限时仍保留手动输入和“翻译剪贴板”。
3. **独立的 OpenAI-compatible Chat Completions 契约。** 每次翻译仅向规范化后的 `<baseURL>/chat/completions` 发送一条严格直译 system 消息和本次原文 user 消息，不携带历史消息或会话 ID；携带 `Authorization: Bearer <key>` 并解析 `choices[0].message.content`。提示词禁止推断上下文或添加原文不存在的实体，并约束技术语境中的 `call` 等易歧义词。模型、目标语言、Base URL 均可配置；不发送固定 `temperature`，以兼容仅接受模型默认温度的 `gpt-5.5` 等模型。
4. **所有配置使用 UserDefaults。** Base URL、模型、目标语言和 API Key 均存 `UserDefaults`。这是用户明确选择的免钥匙串认证方案；应用不会触发 Keychain 授权弹窗，但本机上具备相应权限的进程可能读取明文 Key。任何日志和错误 UI 均不得回显 Key。
5. **翻译任务采用 latest-wins。** 新文本出现时取消旧 `Task`，使用请求序号避免迟到响应覆盖新结果，同时对空白、超长和重复文本做过滤。
6. **Swift Package + shell 打包。** `swift build -c release` 生成可执行文件，脚本组装 `.app/Contents`、Info.plist 和资源，再用 `hdiutil create` 生成 DMG。保留后续在完整 Xcode 环境加入签名与公证的路径。
7. **ATS 例外限制到企业网关域名。** 因用户提供的网关仅为 HTTP，应用包只对 `rd-gateway.patsnap.info` 配置 `NSExceptionAllowsInsecureHTTPLoads`，不全局放开任意 HTTP 域名；界面继续显示明文传输警告。

## Risks / Trade-offs

- [部分应用或网页不暴露 AX 选中文本] → 显示权限/兼容性状态，并提供剪贴板和手动输入兜底。
- [HTTP 网关和 API Key 存在传输风险] → 明确显示非 HTTPS 警告；默认值按用户给定保留，生产环境建议切换 HTTPS。
- [LLM 响应速度和输出格式不稳定] → 使用严格翻译提示词、加载状态、错误重试和 latest-wins 保护。
- [API Key 以明文存放在应用偏好设置] → 设置页和 README 明确风险；不在日志或错误信息中回显 Key。
- [未签名应用首次运行被 Gatekeeper 阻止] → README 说明本地测试方式；正式发布前要求签名与公证。
- [轮询带来轻微资源消耗] → 使用较低频率，只在取词启用时轮询，并限制最大选中文本长度。

## Migration Plan

1. 构建并运行未签名开发产物，完成辅助功能授权和网关配置。
2. 验证常见原生应用及浏览器中的取词行为。
3. 在具备 Developer ID 的构建机上追加 codesign、notarytool 和 stapler 流程。
4. 回滚时退出应用并删除应用；可同时删除 `com.eureka.translator` 的本机偏好设置。

## Open Questions

- 企业网关是否提供 HTTPS 地址以及是否额外要求自定义 Header，当前未知；MVP 按标准 Bearer 鉴权实现。

实现验证时已确认网关模型列表包含 `gpt-5.2`，并以该标识成功完成 Chat Completions 翻译，因此将其作为首次安装和历史空值的默认模型。
