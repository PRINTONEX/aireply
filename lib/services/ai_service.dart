import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/ai_provider_model.dart';

/// AI service that supports multiple providers with automatic fallback.
/// Supported: OpenAI, Gemini, Groq, OpenRouter, Ollama, Custom REST API
class AIService {
  final Dio _dio;

  AIService() : _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 30),
    sendTimeout: const Duration(seconds: 15),
  ));

  /// Send a prompt to the AI provider and get a response.
  /// If [provider] fails, it throws an exception for fallback handling.
  Future<String> sendPrompt({
    required AIProviderModel provider,
    required String prompt,
    String? systemPrompt,
  }) async {
    switch (provider.providerType) {
      case 'openai':
        return _sendOpenAI(provider, prompt, systemPrompt);
      case 'gemini':
        return _sendGemini(provider, prompt, systemPrompt);
      case 'groq':
        return _sendGroq(provider, prompt, systemPrompt);
      case 'openrouter':
        return _sendOpenRouter(provider, prompt, systemPrompt);
      case 'ollama':
        return _sendOllama(provider, prompt, systemPrompt);
      case 'custom':
        return _sendCustom(provider, prompt, systemPrompt);
      default:
        throw UnsupportedError('Unsupported provider type: ${provider.providerType}');
    }
  }

  /// Try multiple providers in priority order until one succeeds
  Future<String> sendPromptWithFallback({
    required List<AIProviderModel> providers,
    required String prompt,
    String? systemPrompt,
  }) async {
    if (providers.isEmpty) {
      throw Exception('No AI providers configured');
    }

    // Sort by priority (lower = higher priority)
    final sortedProviders = List<AIProviderModel>.from(providers)
      ..sort((a, b) => a.priority.compareTo(b.priority));

    List<String> errors = [];
    for (final provider in sortedProviders) {
      if (!provider.isEnabled) continue;
      try {
        debugPrint('Attempting with provider: ${provider.name} (${provider.providerType})');
        final response = await sendPrompt(
          provider: provider,
          prompt: prompt,
          systemPrompt: systemPrompt,
        );
        debugPrint('Success with provider: ${provider.name}');
        return response;
      } catch (e) {
        debugPrint('Provider ${provider.name} failed: $e');
        errors.add('${provider.name}: $e');
      }
    }
    throw Exception('All providers failed: ${errors.join('; ')}');
  }

  /// Test a provider connection
  Future<bool> testConnection(AIProviderModel provider) async {
    try {
      await sendPrompt(
        provider: provider,
        prompt: 'Reply with just "OK"',
        systemPrompt: 'You are a test assistant.',
      );
      return true;
    } catch (e) {
      debugPrint('Connection test failed for ${provider.name}: $e');
      return false;
    }
  }

  // ─── OpenAI ──────────────────────────────────────────────────────────

  Future<String> _sendOpenAI(
    AIProviderModel provider,
    String prompt,
    String? systemPrompt,
  ) async {
    final baseUrl = provider.baseUrl.isNotEmpty
        ? provider.baseUrl
        : 'https://api.openai.com/v1';
    final model = provider.model.isNotEmpty ? provider.model : 'gpt-4o-mini';

    final messages = <Map<String, dynamic>>[];
    if (systemPrompt != null && systemPrompt.isNotEmpty) {
      messages.add({'role': 'system', 'content': systemPrompt});
    }
    messages.add({'role': 'user', 'content': prompt});

    final response = await _dio.post(
      '$baseUrl/chat/completions',
      options: Options(headers: {
        'Authorization': 'Bearer ${provider.apiKey}',
        'Content-Type': 'application/json',
      }),
      data: {
        'model': model,
        'messages': messages,
        'temperature': provider.temperature,
        'max_tokens': provider.maxTokens,
      },
    );

    return response.data['choices'][0]['message']['content'] as String;
  }

  // ─── Gemini ──────────────────────────────────────────────────────────

  Future<String> _sendGemini(
    AIProviderModel provider,
    String prompt,
    String? systemPrompt,
  ) async {
    final baseUrl = provider.baseUrl.isNotEmpty
        ? provider.baseUrl
        : 'https://generativelanguage.googleapis.com/v1beta';
    final model = provider.model.isNotEmpty ? provider.model : 'gemini-2.0-flash';

    final contents = <Map<String, dynamic>>[
      {'parts': [{'text': prompt}]}
    ];

    if (systemPrompt != null && systemPrompt.isNotEmpty) {
      contents.insert(0, {
        'role': 'user',
        'parts': [{'text': 'System: $systemPrompt'}]
      });
    }

    final response = await _dio.post(
      '$baseUrl/models/$model:generateContent?key=${provider.apiKey}',
      options: Options(headers: {'Content-Type': 'application/json'}),
      data: {
        'contents': contents,
        'generationConfig': {
          'temperature': provider.temperature,
          'maxOutputTokens': provider.maxTokens,
        },
      },
    );

    final candidates = response.data['candidates'] as List?;
    if (candidates == null || candidates.isEmpty) {
      throw Exception('Gemini: No response candidates');
    }
    return candidates[0]['content']['parts'][0]['text'] as String;
  }

  // ─── Groq ────────────────────────────────────────────────────────────

  Future<String> _sendGroq(
    AIProviderModel provider,
    String prompt,
    String? systemPrompt,
  ) async {
    final baseUrl = provider.baseUrl.isNotEmpty
        ? provider.baseUrl
        : 'https://api.groq.com/openai/v1';
    final model = provider.model.isNotEmpty ? provider.model : 'llama-3.3-70b-versatile';

    final messages = <Map<String, dynamic>>[];
    if (systemPrompt != null && systemPrompt.isNotEmpty) {
      messages.add({'role': 'system', 'content': systemPrompt});
    }
    messages.add({'role': 'user', 'content': prompt});

    final response = await _dio.post(
      '$baseUrl/chat/completions',
      options: Options(headers: {
        'Authorization': 'Bearer ${provider.apiKey}',
        'Content-Type': 'application/json',
      }),
      data: {
        'model': model,
        'messages': messages,
        'temperature': provider.temperature,
        'max_tokens': provider.maxTokens,
      },
    );

    return response.data['choices'][0]['message']['content'] as String;
  }

  // ─── OpenRouter ──────────────────────────────────────────────────────

  Future<String> _sendOpenRouter(
    AIProviderModel provider,
    String prompt,
    String? systemPrompt,
  ) async {
    final baseUrl = provider.baseUrl.isNotEmpty
        ? provider.baseUrl
        : 'https://openrouter.ai/api/v1';
    final model = provider.model.isNotEmpty ? provider.model : 'openai/gpt-4o-mini';

    final messages = <Map<String, dynamic>>[];
    if (systemPrompt != null && systemPrompt.isNotEmpty) {
      messages.add({'role': 'system', 'content': systemPrompt});
    }
    messages.add({'role': 'user', 'content': prompt});

    final response = await _dio.post(
      '$baseUrl/chat/completions',
      options: Options(headers: {
        'Authorization': 'Bearer ${provider.apiKey}',
        'Content-Type': 'application/json',
        'HTTP-Referer': 'https://aireply.app',
        'X-Title': 'AI Reply',
      }),
      data: {
        'model': model,
        'messages': messages,
        'temperature': provider.temperature,
        'max_tokens': provider.maxTokens,
      },
    );

    return response.data['choices'][0]['message']['content'] as String;
  }

  // ─── Ollama ──────────────────────────────────────────────────────────

  Future<String> _sendOllama(
    AIProviderModel provider,
    String prompt,
    String? systemPrompt,
  ) async {
    final baseUrl = provider.baseUrl.isNotEmpty
        ? provider.baseUrl
        : 'http://localhost:11434';
    final model = provider.model.isNotEmpty ? provider.model : 'llama3.2';

    String fullPrompt = prompt;
    if (systemPrompt != null && systemPrompt.isNotEmpty) {
      fullPrompt = 'System: $systemPrompt\n\nUser: $prompt';
    }

    final response = await _dio.post(
      '$baseUrl/api/generate',
      options: Options(headers: {'Content-Type': 'application/json'}),
      data: {
        'model': model,
        'prompt': fullPrompt,
        'stream': false,
        'options': {
          'temperature': provider.temperature,
          'num_predict': provider.maxTokens,
        },
      },
    );

    return response.data['response'] as String;
  }

  // ─── Custom REST API ─────────────────────────────────────────────────

  Future<String> _sendCustom(
    AIProviderModel provider,
    String prompt,
    String? systemPrompt,
  ) async {
    if (provider.baseUrl.isEmpty) {
      throw Exception('Custom provider requires a Base URL');
    }

    final headers = <String, dynamic>{
      'Content-Type': 'application/json',
    };
    if (provider.apiKey.isNotEmpty) {
      headers['Authorization'] = 'Bearer ${provider.apiKey}';
    }

    final messages = <Map<String, dynamic>>[];
    if (systemPrompt != null && systemPrompt.isNotEmpty) {
      messages.add({'role': 'system', 'content': systemPrompt});
    }
    messages.add({'role': 'user', 'content': prompt});

    final response = await _dio.post(
      provider.baseUrl,
      options: Options(headers: headers),
      data: {
        'model': provider.model,
        'messages': messages,
        'temperature': provider.temperature,
        'max_tokens': provider.maxTokens,
      },
    );

    // Try to extract response from common API formats
    final data = response.data;
    if (data is Map) {
      if (data['choices'] is List) {
        return data['choices'][0]['message']['content'] as String;
      }
      if (data['response'] is String) {
        return data['response'] as String;
      }
      if (data['candidates'] is List) {
        return data['candidates'][0]['content']['parts'][0]['text'] as String;
      }
      if (data['content'] is String) {
        return data['content'] as String;
      }
    }
    return data.toString();
  }
}
