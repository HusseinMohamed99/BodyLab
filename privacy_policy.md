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
