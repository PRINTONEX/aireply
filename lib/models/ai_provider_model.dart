class AIProviderModel {
  final String id;
  final String name;
  final String apiKey;
  final String baseUrl;
  final String model;
  final double temperature;
  final int maxTokens;
  final bool isEnabled;
  final int priority;
  final String providerType;
  final DateTime createdAt;

  AIProviderModel({
    required this.id,
    required this.name,
    this.apiKey = '',
    this.baseUrl = '',
    this.model = '',
    this.temperature = 0.7,
    this.maxTokens = 150,
    this.isEnabled = true,
    this.priority = 0,
    required this.providerType,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  AIProviderModel copyWith({
    String? id,
    String? name,
    String? apiKey,
    String? baseUrl,
    String? model,
    double? temperature,
    int? maxTokens,
    bool? isEnabled,
    int? priority,
    String? providerType,
    DateTime? createdAt,
  }) {
    return AIProviderModel(
      id: id ?? this.id,
      name: name ?? this.name,
      apiKey: apiKey ?? this.apiKey,
      baseUrl: baseUrl ?? this.baseUrl,
      model: model ?? this.model,
      temperature: temperature ?? this.temperature,
      maxTokens: maxTokens ?? this.maxTokens,
      isEnabled: isEnabled ?? this.isEnabled,
      priority: priority ?? this.priority,
      providerType: providerType ?? this.providerType,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
