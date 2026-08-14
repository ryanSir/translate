## Why

在 macOS 上阅读英文资料时，用户需要一个无需切换窗口、选中文字即可快速获得中文结果的轻量翻译工具。应用应保持低打扰，并允许连接企业内部的 OpenAI-compatible LLM 网关，避免绑定特定公共翻译服务。

## What Changes

- 新增一个原生 macOS 菜单栏应用和可置顶的紧凑翻译浮窗。
- 通过 macOS Accessibility API 监听当前选中的单词或句子，并自动触发翻译。
- 新增手动输入、复制结果、暂停/恢复取词和菜单栏控制等基础交互。
- 新增 OpenAI-compatible Chat Completions 翻译客户端，默认网关为 `http://rd-gateway.patsnap.info/v1`。
- 新增设置界面，支持配置 Base URL、模型名、目标语言和 API Key；API Key 按用户要求保存于普通应用偏好设置，不使用 macOS 钥匙串。
- 新增辅助功能权限引导、网络与配置错误提示，以及可重复执行的 `.app`/`.dmg` 打包脚本。

## Capabilities

### New Capabilities

- `selection-translation`: 全局选中文字检测、去抖、自动翻译及权限降级行为。
- `llm-translation`: OpenAI-compatible LLM 网关配置、请求契约、结果解析和错误处理。
- `floating-translator-ui`: 常驻浮窗、菜单栏、手动输入、状态展示和设置交互。
- `macos-distribution`: 原生应用元数据、构建验证和 DMG 产物生成。

### Modified Capabilities

无。

## Impact

- 新建 Swift Package 原生 macOS 工程，使用 SwiftUI、AppKit、ApplicationServices 和 URLSession。
- 运行时会访问用户配置的 LLM 网关，并请求 macOS 辅助功能权限读取其他应用中的选中文本。
- API Key 不进入源码、日志或打包产物，但按用户要求以明文保存于本机 UserDefaults。
- 构建环境仅有 Command Line Tools 时使用 Swift Package 和 `hdiutil` 完成未签名本地构建；正式分发仍需开发者证书签名与公证。
