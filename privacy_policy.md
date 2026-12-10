## Privacy Policy

BodyLab takes your privacy seriously. This policy explains what the app stores and what limited technical data may be exchanged when optional build features are enabled.

## What is stored — only on your device

BodyLab does not require an account and does not upload your body data anywhere. Your inputs (gender, height, age, weight, activity level, target weight, waist), onboarding state, and your last 20 checks (BMI, calories, score and date) are stored only on your device, using local storage (SharedPreferences). You can delete your check history at any time from the history screen ("Clear history"), and uninstalling the app removes all local data completely.

## Firebase (Core & Remote Config)

The app initialises Firebase (`firebase_core` and `firebase_remote_config`, project `bodylab-92ad4`) at startup with Firebase Analytics disabled. Remote Config fetches non-personal app-configuration parameters (`force_update_enabled`, `min_supported_version`, `latest_version`) with safe local defaults so the app continues to work fully offline. No body measurements, inputs, or personal usage analytics are sent to Firebase.

## Crash reporting (Sentry)

In builds configured with a Sentry DSN (`--dart-define=SENTRY_DSN`), crash reports are sent to Sentry (`sentry_flutter`) to help identify and fix app crashes. Crash reports contain no body measurements, no user inputs, and no personal identifiers beyond the technical crash context Sentry needs to group stack traces (`sendDefaultPii` is disabled). Builds without a Sentry DSN do not send any crash data.

## Cookies and advertising

BodyLab does not use cookies, does not display advertisements, and does not sell or share your body data with third parties.

## Links to third-party websites

BodyLab does not include links to third-party websites, so third-party privacy policies are not applicable.

## Security

Your body measurements and check history never leave your device. Any optional crash or remote-configuration requests use standard encrypted HTTPS transport. Please be aware that no app or device can guarantee 100% security from external threats.

## Changes to this Privacy Policy

This Privacy Policy is effective as of 6 December 2026 and will remain in effect except for future changes. If any updates are made, they will be posted on this page.

## Contact Information

For any questions or concerns regarding this privacy policy, please get in touch with us at [husseinhtm99@gmail.com](mailto:husseinhtm99@gmail.com)

---

## 隐私政策（简体中文）

BodyLab 重视您的隐私。本政策说明应用存储哪些数据，以及在启用可选构建功能时可能交换的有限技术数据。

### 仅存储在您的设备上

BodyLab 不需要账户，也不会将您的身体数据上传到任何地方。您的输入（性别、身高、年龄、体重、活动水平、目标体重、腰围）、引导状态以及最近 20 次检查（BMI、卡路里、分数和日期）仅通过本地存储（SharedPreferences）保存在您的设备上。您可以随时在历史记录页面删除检查历史（“Clear history”），卸载应用将完全删除所有本地数据。

### Firebase（Core 与 Remote Config）

应用在启动时会初始化 Firebase（`firebase_core` 与 `firebase_remote_config`，项目 `bodylab-92ad4`），且已禁用 Firebase Analytics。Remote Config 仅获取非个人化的应用配置参数（`force_update_enabled`、`min_supported_version`、`latest_version`），并带有安全的本地默认值，因此应用可完全离线工作。不会向 Firebase 发送任何身体测量数据、输入或个人使用分析数据。

### 崩溃报告（Sentry）

在配置了 Sentry DSN 的构建版本中（`--dart-define=SENTRY_DSN`），崩溃报告会发送至 Sentry（`sentry_flutter`），以帮助识别和修复应用崩溃。崩溃报告不包含身体测量数据、用户输入或个人标识符，仅包含 Sentry 对堆栈跟踪进行分组所需的技术崩溃上下文（已禁用 `sendDefaultPii`）。未配置 Sentry DSN 的构建版本不会发送任何崩溃数据。

### Cookie 与广告

BodyLab 不使用 Cookie，不展示广告，也不会向第三方出售或分享您的身体数据。

### 第三方网站链接

BodyLab 不包含第三方网站链接，因此不适用第三方隐私政策。

### 安全

您的身体测量数据和检查历史永远不会离开您的设备。任何可选的崩溃或远程配置请求均使用标准的加密 HTTPS 传输。请注意，没有任何应用或设备能保证 100% 免受外部威胁。

### 本隐私政策的变更

本隐私政策自 2026 年 12 月 6 日起生效，在未来变更前持续有效。如有更新，将发布在本页面。

### 联系方式

如对本隐私政策有任何疑问，请通过 [husseinhtm99@gmail.com](mailto:husseinhtm99@gmail.com) 与我们联系。
