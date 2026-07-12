import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../providers/app_providers.dart';
import '../models/ai_provider_model.dart';
import '../core/theme.dart';
import '../core/constants.dart';

class AIProvidersScreen extends ConsumerWidget {
  const AIProvidersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providers = ref.watch(aiProvidersProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Providers'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddProviderSheet(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Provider'),
      ),
      body: providers.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.smart_toy_outlined,
                    size: 64,
                    color: isDark ? Colors.grey[600] : Colors.grey[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No AI providers configured',
                    style: TextStyle(
                      fontSize: 16,
                      color: isDark ? Colors.grey[400] : Colors.grey[500],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add OpenAI, Gemini, or other providers',
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.grey[500] : Colors.grey[400],
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: providers.length,
              itemBuilder: (context, index) {
                final provider = providers[index];
                return _ProviderCard(
                  provider: provider,
                  isDark: isDark,
                  onToggle: () =>
                      ref.read(aiProvidersProvider.notifier).toggleProvider(provider.id),
                  onEdit: () => _showEditProviderSheet(context, ref, provider),
                  onDelete: () =>
                      ref.read(aiProvidersProvider.notifier).deleteProvider(provider.id),
                  onTest: () => _testProvider(context, ref, provider),
                );
              },
            ),
    );
  }

  Future<void> _testProvider(
      BuildContext context, WidgetRef ref, AIProviderModel provider) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    scaffoldMessenger.showSnackBar(
      SnackBar(
        content: Text('Testing ${provider.name}...'),
        duration: const Duration(seconds: 30),
      ),
    );

    final success =
        await ref.read(aiProvidersProvider.notifier).testProvider(provider);

    scaffoldMessenger.hideCurrentSnackBar();
    scaffoldMessenger.showSnackBar(
      SnackBar(
        content: Text(success
            ? '✓ ${provider.name} connection successful!'
            : '✗ ${provider.name} connection failed'),
        backgroundColor: success ? AppTheme.successColor : AppTheme.errorColor,
      ),
    );
  }

  void _showAddProviderSheet(BuildContext context, WidgetRef ref) {
    _showProviderSheet(context, ref, provider: null);
  }

  void _showEditProviderSheet(
      BuildContext context, WidgetRef ref, AIProviderModel provider) {
    _showProviderSheet(context, ref, provider: provider);
  }

  void _showProviderSheet(
      BuildContext context, WidgetRef ref, {AIProviderModel? provider}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _ProviderFormSheet(
        existingProvider: provider,
        onSave: (updatedProvider) {
          ref.read(aiProvidersProvider.notifier).saveProvider(updatedProvider);
        },
      ),
    );
  }
}

class _ProviderCard extends StatelessWidget {
  final AIProviderModel provider;
  final bool isDark;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onTest;

  const _ProviderCard({
    required this.provider,
    required this.isDark,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    required this.onTest,
  });

  @override
  Widget build(BuildContext context) {
    final info = AppConstants.providerTypes[provider.providerType];

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        elevation: 0,
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: provider.isEnabled
                ? AppTheme.successColor.withValues(alpha: 0.3)
                : (isDark ? Colors.grey[800]! : Colors.grey[200]!),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    info?.icon ?? '🔗',
                    style: const TextStyle(fontSize: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          provider.name,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        Text(
                          provider.providerType.toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.grey[500] : Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      Switch(
                        value: provider.isEnabled,
                        onChanged: (_) => onToggle(),
                        activeTrackColor: AppTheme.successColor,
                      ),
                      Text(
                        provider.isEnabled ? 'Enabled' : 'Disabled',
                        style: TextStyle(
                          fontSize: 11,
                          color: provider.isEnabled
                              ? AppTheme.successColor
                              : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Details
              _DetailRow(label: 'Model', value: provider.model),
              _DetailRow(
                  label: 'Temperature',
                  value: provider.temperature.toStringAsFixed(1)),
              _DetailRow(
                  label: 'Max Tokens', value: provider.maxTokens.toString()),
              if (provider.baseUrl.isNotEmpty)
                _DetailRow(label: 'Base URL', value: provider.baseUrl),
              const SizedBox(height: 12),
              // Actions
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onTest,
                      icon: const Icon(Icons.flash_on_rounded, size: 18),
                      label: const Text('Test'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.infoColor,
                        side: const BorderSide(color: AppTheme.infoColor),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: 'Edit',
                  ),
                  IconButton(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline),
                    color: AppTheme.errorColor,
                    tooltip: 'Delete',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[500],
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[400],
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProviderFormSheet extends StatefulWidget {
  final AIProviderModel? existingProvider;
  final Function(AIProviderModel) onSave;

  const _ProviderFormSheet({
    this.existingProvider,
    required this.onSave,
  });

  @override
  State<_ProviderFormSheet> createState() => _ProviderFormSheetState();
}

class _ProviderFormSheetState extends State<_ProviderFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _apiKeyController;
  late final TextEditingController _baseUrlController;
  late final TextEditingController _modelController;

  String _providerType = 'openai';
  double _temperature = 0.7;
  int _maxTokens = 150;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.existingProvider;
    _providerType = p?.providerType ?? 'openai';
    _temperature = p?.temperature ?? 0.7;
    _maxTokens = p?.maxTokens ?? 150;
    _nameController = TextEditingController(text: p?.name ?? '');
    _apiKeyController = TextEditingController(text: p?.apiKey ?? '');
    _baseUrlController = TextEditingController(text: p?.baseUrl ?? '');
    _modelController = TextEditingController(text: p?.model ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _apiKeyController.dispose();
    _baseUrlController.dispose();
    _modelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey[600] : Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                widget.existingProvider == null
                    ? 'Add AI Provider'
                    : 'Edit ${widget.existingProvider!.name}',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 20),

              // Provider Type
              if (widget.existingProvider == null) ...[
                DropdownButtonFormField<String>(
                  value: _providerType.isNotEmpty ? _providerType : null,
                  decoration: InputDecoration(
                    labelText: 'Provider Type',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: AppConstants.providerTypes.entries.map((e) {
                    final info = e.value;
                    return DropdownMenuItem(
                      value: e.key,
                      child: Text('${info.icon} ${info.name}'),
                    );
                  }).toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setState(() {
                        _providerType = v;
                        final info = AppConstants.providerTypes[v]!;
                        _nameController.text = info.name;
                        _modelController.text = info.defaultModel;
                        _baseUrlController.text = info.defaultBaseUrl;
                      });
                    }
                  },
                  validator: (v) => v == null ? 'Select provider type' : null,
                ),
                const SizedBox(height: 12),
              ],

              // Name
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Provider Name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Enter a name' : null,
              ),
              const SizedBox(height: 12),

              // API Key
              TextFormField(
                controller: _apiKeyController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'API Key',
                  hintText: 'sk-...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (v) {
                  if (_providerType != 'ollama' &&
                      (v == null || v.isEmpty)) {
                    return 'API Key required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Model
              TextFormField(
                controller: _modelController,
                decoration: InputDecoration(
                  labelText: 'Model',
                  hintText: AppConstants.providerTypes[_providerType]?.defaultModel,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Enter model name' : null,
              ),
              const SizedBox(height: 12),

              // Base URL
              TextFormField(
                controller: _baseUrlController,
                decoration: InputDecoration(
                  labelText: 'Base URL (optional)',
                  hintText: AppConstants.providerTypes[_providerType]?.defaultBaseUrl,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Temperature & Max Tokens
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Temperature: ${_temperature.toStringAsFixed(1)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                        Slider(
                          value: _temperature,
                          min: 0,
                          max: 2,
                          divisions: 20,
                          onChanged: (v) =>
                              setState(() => _temperature = v),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      initialValue: _maxTokens.toString(),
                      decoration: InputDecoration(
                        labelText: 'Max Tokens',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (v) =>
                          _maxTokens = int.tryParse(v) ?? 150,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isSaving ? null : _save,
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(widget.existingProvider == null
                          ? 'Add Provider'
                          : 'Save Changes'),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final provider = AIProviderModel(
      id: widget.existingProvider?.id ?? const Uuid().v4(),
      name: _nameController.text,
      providerType: _providerType,
      apiKey: _apiKeyController.text,
      model: _modelController.text,
      baseUrl: _baseUrlController.text,
      temperature: _temperature,
      maxTokens: _maxTokens,
      isEnabled: widget.existingProvider?.isEnabled ?? true,
      priority: widget.existingProvider?.priority ?? 0,
    );

    widget.onSave(provider);
    Navigator.pop(context);
  }
}
