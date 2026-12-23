/// Build-time configuration. Values come from the git-ignored `env.json`:
///
///   flutter run --dart-define-from-file=env.json
///
/// Values are still compiled into the app, so restrict the key in Google Cloud.
class Env {
  static const String geminiApiKey = String.fromEnvironment('GEMINI_API_KEY');
}
