import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_providers.dart';
import '../core/theme.dart';
import '../services/reply_engine.dart';

class PromptManagerScreen extends ConsumerWidget {
  const PromptManagerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final conversations = ref.watch(conversationsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Find contacts with custom prompts
    final contactPrompts = conversations
        .where((c) => c.customPrompt != null && c.customPrompt!.isNotEmpty)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Prompt Manager'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Global Prompt Section
          Text(
            'GLOBAL PROMPT',
            style: AppTheme.sectionTitle(isDark: isDark),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: AppTheme.cardDecoration(isDark: isDark),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'This prompt applies to all conversations unless overridden.',
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  maxLines: 6,
                  controller: TextEditingController(
                    text: settings.globalPrompt,
                  ),
                  decoration: InputDecoration(
                    hintText:
                        'e.g., You are a helpful assistant. Answer politely and briefly...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                  onChanged: (value) {
                    ref
                        .read(settingsProvider.notifier)
                        .setGlobalPrompt(value);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 16,
                      color: AppTheme.infoColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'The global prompt acts as system instructions for the AI.',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey[500] : Colors.grey[500],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Per-Contact Prompts
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'CONTACT PROMPTS',
                style: AppTheme.sectionTitle(isDark: isDark),
              ),
              Text(
                '${contactPrompts.length} configured',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.grey[500] : Colors.grey[500],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          if (contactPrompts.isEmpty)
            Container(
              decoration: AppTheme.cardDecoration(isDark: isDark),
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.person_outline_rounded,
                      size: 40,
                      color: isDark ? Colors.grey[600] : Colors.grey[400],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No contact-specific prompts yet',
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.grey[400] : Colors.grey[500],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Set custom prompts from the Conversations screen',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey[500] : Colors.grey[400],
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...contactPrompts.map((conv) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    decoration: AppTheme.cardDecoration(isDark: isDark),
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: AppTheme.appColor(conv.packageName)
                              .withValues(alpha: 0.2),
                          child: Text(
                            conv.contactName.isNotEmpty
                                ? conv.contactName[0].toUpperCase()
                                : '?',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.appColor(conv.packageName),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                conv.contactName,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                conv.customPrompt!,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDark
                                      ? Colors.grey[400]
                                      : Colors.grey[600],
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.edit_outlined,
                            color: AppTheme.infoColor,
                          ),
                          onPressed: () {
                            // Navigate to conversation details
                          },
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.delete_outline,
                            color: AppTheme.errorColor,
                          ),
                          onPressed: () async {
                            await ReplyEngine().setContactCustomPrompt(
                                conv.contactName, '');
                            ref
                                .read(conversationsProvider.notifier)
                                .refresh();
                          },
                        ),
                      ],
                    ),
                  ),
                )),

          const SizedBox(height: 24),

          // Prompt Suggestions
          Text(
            'PROMPT TEMPLATES',
            style: AppTheme.sectionTitle(isDark: isDark),
          ),
          const SizedBox(height: 8),
          _PromptTemplateCard(
            title: 'Professional Assistant',
            prompt:
                'You are a professional AI assistant. Respond courteously and concisely. For inquiries beyond your scope, recommend contacting support.',
            isDark: isDark,
            onApply: (prompt) {
              ref
                  .read(settingsProvider.notifier)
                  .setGlobalPrompt(prompt);
            },
          ),
          const SizedBox(height: 8),
          _PromptTemplateCard(
            title: 'Friendly & Casual',
            prompt:
                'You are a friendly assistant. Use casual language and emojis occasionally. Keep responses short and warm.',
            isDark: isDark,
            onApply: (prompt) {
              ref
                  .read(settingsProvider.notifier)
                  .setGlobalPrompt(prompt);
            },
          ),
          const SizedBox(height: 8),
          _PromptTemplateCard(
            title: 'Business Formal',
            prompt:
                'You represent a professional business. Respond with proper grammar and formal tone. Acknowledge the message and provide clear, structured responses.',
            isDark: isDark,
            onApply: (prompt) {
              ref
                  .read(settingsProvider.notifier)
                  .setGlobalPrompt(prompt);
            },
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _PromptTemplateCard extends StatelessWidget {
  final String title;
  final String prompt;
  final bool isDark;
  final Function(String) onApply;

  const _PromptTemplateCard({
    required this.title,
    required this.prompt,
    required this.isDark,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppTheme.cardDecoration(isDark: isDark),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                size: 18,
                color: AppTheme.infoColor,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => onApply(prompt),
                icon: const Icon(Icons.copy_rounded, size: 16),
                label: const Text('Apply'),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.infoColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            prompt,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}
