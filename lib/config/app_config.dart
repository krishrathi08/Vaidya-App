/// Build-time settings, passed with --dart-define (see config/dart_defines.example.json).
///
/// Nothing in here is a secret that ships safely: any value compiled into a
/// mobile app can be extracted from the binary. Restrict and rate-limit keys.
class AppConfig {
  const AppConfig._();

  /// Gemini API key for the chat assistant. Empty disables the assistant.
  static const String geminiApiKey =
      String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');

  /// WhatsApp number (digits only, with country code) that receives refill
  /// requests. Empty hides the WhatsApp refill option.
  static const String refillWhatsapp =
      String.fromEnvironment('REFILL_WHATSAPP', defaultValue: '');

  static bool get hasGeminiKey => geminiApiKey.isNotEmpty;
  static bool get hasRefillWhatsapp => refillWhatsapp.isNotEmpty;
}
