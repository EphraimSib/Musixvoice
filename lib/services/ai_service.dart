import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AiPreset {
  final String id;
  final String name;
  final String baseUrl;
  final String model;
  final bool anthropic; // uses Anthropic's own message format
  const AiPreset(this.id, this.name, this.baseUrl, this.model, {this.anthropic = false});
}

/// Optional cloud AI. The user adds their own API key, so no key is ever
/// stored inside the APK. Works with many providers: most use the same
/// "chat completions" format, and Claude has its own.
class AiService extends ChangeNotifier {
  static const presets = <AiPreset>[
    AiPreset('deepseek', 'DeepSeek', 'https://api.deepseek.com', 'deepseek-chat'),
    AiPreset('claude', 'Claude (Anthropic)', 'https://api.anthropic.com/v1', 'claude-sonnet-5-5',
        anthropic: true),
    AiPreset('openai', 'OpenAI', 'https://api.openai.com/v1', 'gpt-4o-mini'),
    AiPreset('gemini', 'Google Gemini',
        'https://generativelanguage.googleapis.com/v1beta/openai', 'gemini-2.0-flash'),
    AiPreset('groq', 'Groq', 'https://api.groq.com/openai/v1', 'llama-3.3-70b-versatile'),
    AiPreset('openrouter', 'OpenRouter', 'https://openrouter.ai/api/v1', 'openai/gpt-4o-mini'),
    AiPreset('mistral', 'Mistral', 'https://api.mistral.ai/v1', 'mistral-small-latest'),
    AiPreset('custom', 'Other (any OpenAI-style provider)', '', ''),
  ];

  static const _secure = FlutterSecureStorage();

  String presetId = 'deepseek';
  String apiKey = '';
  String baseUrl = 'https://api.deepseek.com';
  String model = 'deepseek-chat';

  AiPreset get preset => presets.firstWhere((p) => p.id == presetId, orElse: () => presets.first);
  bool get hasKey => apiKey.trim().isNotEmpty;
  String get providerName => preset.name;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    presetId = prefs.getString('ai_provider') ?? 'deepseek';
    if (!presets.any((p) => p.id == presetId)) presetId = 'deepseek';
    baseUrl = prefs.getString('ai_base') ?? preset.baseUrl;
    model = prefs.getString('ai_model') ?? preset.model;
    var key = '';
    try {
      key = await _secure.read(key: 'ai_key') ?? '';
    } catch (_) {}
    if (key.isEmpty) {
      // Older versions kept the key in normal settings: move it to secure storage.
      key = prefs.getString('ai_key') ?? '';
      if (key.isNotEmpty) {
        try {
          await _secure.write(key: 'ai_key', value: key);
          await prefs.remove('ai_key');
        } catch (_) {}
      }
    }
    apiKey = key;
  }

  Future<void> save(String id, String key, {String? base, String? modelName}) async {
    presetId = id;
    apiKey = key.trim();
    final p = preset;
    baseUrl = (base == null || base.trim().isEmpty) ? p.baseUrl : base.trim();
    model = (modelName == null || modelName.trim().isEmpty) ? p.model : modelName.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ai_provider', presetId);
    await prefs.setString('ai_base', baseUrl);
    await prefs.setString('ai_model', model);
    try {
      await _secure.write(key: 'ai_key', value: apiKey);
      await prefs.remove('ai_key');
    } catch (_) {
      await prefs.setString('ai_key', apiKey); // fallback if secure storage fails
    }
    notifyListeners();
  }

  Exception _fail(int code) {
    final msg = switch (code) {
      400 => 'The provider did not accept the request. Check the model name.',
      401 || 403 => 'Key not accepted. Check that you pasted the right key.',
      404 => 'Address or model not found. Check the web address and model name.',
      429 => 'Too many requests, or the account is out of credit.',
      _ => 'AI error $code',
    };
    return Exception(msg);
  }

  Future<String> ask(String prompt, {String system = '', int maxTokens = 600}) async {
    if (!hasKey) throw Exception('Add an AI key in Settings first.');
    final base = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (base.isEmpty || model.trim().isEmpty) {
      throw Exception('Add the provider web address and model name in Settings.');
    }
    final http.Response r;
    if (preset.anthropic) {
      r = await http
          .post(
            Uri.parse('$base/messages'),
            headers: {
              'x-api-key': apiKey,
              'anthropic-version': '2023-06-01',
              'content-type': 'application/json',
            },
            body: jsonEncode({
              'model': model,
              'max_tokens': maxTokens,
              'system': system,
              'messages': [
                {'role': 'user', 'content': prompt}
              ],
            }),
          )
          .timeout(const Duration(seconds: 40));
      if (r.statusCode != 200) throw _fail(r.statusCode);
      return (jsonDecode(r.body)['content'][0]['text'] as String).trim();
    }
    r = await http
        .post(
          Uri.parse('$base/chat/completions'),
          headers: {
            'Authorization': 'Bearer $apiKey',
            'content-type': 'application/json',
          },
          body: jsonEncode({
            'model': model,
            'max_tokens': maxTokens,
            'messages': [
              if (system.isNotEmpty) {'role': 'system', 'content': system},
              {'role': 'user', 'content': prompt},
            ],
          }),
        )
        .timeout(const Duration(seconds: 40));
    if (r.statusCode != 200) throw _fail(r.statusCode);
    return (jsonDecode(r.body)['choices'][0]['message']['content'] as String).trim();
  }

  /// Sends a tiny message to check the key. Returns null when it works.
  Future<String?> test() async {
    try {
      await ask('Reply with the word OK.', maxTokens: 10);
      return null;
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    }
  }
}
