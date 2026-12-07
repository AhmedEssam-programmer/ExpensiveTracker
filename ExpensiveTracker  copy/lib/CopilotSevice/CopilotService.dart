import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException;
import 'package:http/http.dart' as http;

class ChatMessage {
  final String role;
  final String content;
  ChatMessage({required this.role, required this.content});

  Map<String, dynamic> toJson() => {'role': role, 'content': content};
}

enum CopilotErrorKind {
  offline,
  timeout,
  badKey,
  rateLimited,
  serverDown,
  unknown,
}

class CopilotException implements Exception {
  final CopilotErrorKind kind;
  final String message;
  final Object? cause;
  const CopilotException({
    required this.kind,
    required this.message,
    this.cause,
  });
  @override
  String toString() => message;
}

class CopilotService {
  static const String _apiKey =
      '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';

  static const String _endpoint =
      'https://openrouter.ai/api/v1/chat/completions';
  static const String _model = 'nvidia/nemotron-3-ultra-550b-a55b:free';

  final List<ChatMessage> _history = [];
  List<ChatMessage> get history => List.unmodifiable(_history);

  void reset() => _history.clear();

  Future<String> send(
      String userMessage, {
        required String systemPrompt,
      }) async {
    if (_apiKey.isEmpty) {
      throw const CopilotException(
        kind: CopilotErrorKind.badKey,
        message: 'Missing OpenRouter API key.',
      );
    }

    _history.add(ChatMessage(role: 'user', content: userMessage));

    try {
      final res = await http
          .post(
        Uri.parse(_endpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
          'HTTP-Referer': 'https://localhost',
          'X-Title': 'Expense Tracker Copilot',
        },
        body: jsonEncode({
          'model': _model,
          'stream': false,
          'temperature': 0.7,
          'messages': [
            {'role': 'system', 'content': systemPrompt},
            ..._history.map((m) => m.toJson()),
          ],
        }),
      )
          .timeout(const Duration(seconds: 60));

      if (res.statusCode == 401 || res.statusCode == 403) {
        throw const CopilotException(
          kind: CopilotErrorKind.badKey,
          message: 'API key rejected by OpenRouter.',
        );
      }
      if (res.statusCode == 429) {
        throw const CopilotException(
          kind: CopilotErrorKind.rateLimited,
          message: 'Too many requests — slow down a bit.',
        );
      }
      if (res.statusCode >= 500) {
        throw const CopilotException(
          kind: CopilotErrorKind.serverDown,
          message: 'The AI service is having trouble. Try again shortly.',
        );
      }
      if (res.statusCode != 200) {
        throw CopilotException(
          kind: CopilotErrorKind.unknown,
          message: 'HTTP ${res.statusCode}: ${res.body}',
        );
      }

      final data = jsonDecode(res.body) as Map<String, dynamic>;

      if (data['error'] != null) {
        final err = data['error'];
        throw CopilotException(
          kind: CopilotErrorKind.unknown,
          message: 'OpenRouter error: ${err is Map ? err['message'] : err}',
        );
      }

      final choices = data['choices'] as List?;
      if (choices == null || choices.isEmpty) {
        throw const CopilotException(
          kind: CopilotErrorKind.unknown,
          message: 'Empty response from the model.',
        );
      }

      final reply =
      (choices[0]['message']['content'] as String).trim();
      _history.add(ChatMessage(role: 'assistant', content: reply));
      return reply;
    } on TimeoutException {
      _safeRollback(userMessage);
      throw const CopilotException(
        kind: CopilotErrorKind.timeout,
        message: "The request took too long. Check your connection.",
      );
    } on SocketException catch (e) {
      _safeRollback(userMessage);
      throw CopilotException(
        kind: CopilotErrorKind.offline,
        message: "You're offline. Reconnect and try again.",
        cause: e,
      );
    } on http.ClientException catch (e) {
      _safeRollback(userMessage);
      throw CopilotException(
        kind: CopilotErrorKind.offline,
        message: "Network error. Check your connection.",
        cause: e,
      );
    } catch (_) {
      _safeRollback(userMessage);
      rethrow;
    }
  }

  void _safeRollback(String userMessage) {
    if (_history.isNotEmpty &&
        _history.last.role == 'user' &&
        _history.last.content == userMessage) {
      _history.removeLast();
    }
  }
}