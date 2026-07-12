class AppSettings {
  bool isDarkMode;
  bool serviceEnabled;
  int defaultDelaySeconds;
  bool autoReplyEnabled;
  String defaultProviderId;
  String globalPrompt;
  bool ignoreGroups;
  bool ignoreArchived;
  bool onlyUnknownContacts;
  String? businessHoursStart;
  String? businessHoursEnd;
  int cooldownMinutes;
  bool preventDuplicateReplies;
  String? selectedLanguage;

  AppSettings({
    this.isDarkMode = false,
    this.serviceEnabled = false,
    this.defaultDelaySeconds = 5,
    this.autoReplyEnabled = true,
    this.defaultProviderId = '',
    this.globalPrompt = '',
    this.ignoreGroups = false,
    this.ignoreArchived = false,
    this.onlyUnknownContacts = false,
    this.businessHoursStart,
    this.businessHoursEnd,
    this.cooldownMinutes = 5,
    this.preventDuplicateReplies = true,
    this.selectedLanguage,
  });

  AppSettings copyWith({
    bool? isDarkMode,
    bool? serviceEnabled,
    int? defaultDelaySeconds,
    bool? autoReplyEnabled,
    String? defaultProviderId,
    String? globalPrompt,
    bool? ignoreGroups,
    bool? ignoreArchived,
    bool? onlyUnknownContacts,
    String? businessHoursStart,
    String? businessHoursEnd,
    int? cooldownMinutes,
    bool? preventDuplicateReplies,
    String? selectedLanguage,
  }) {
    return AppSettings(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      serviceEnabled: serviceEnabled ?? this.serviceEnabled,
      defaultDelaySeconds: defaultDelaySeconds ?? this.defaultDelaySeconds,
      autoReplyEnabled: autoReplyEnabled ?? this.autoReplyEnabled,
      defaultProviderId: defaultProviderId ?? this.defaultProviderId,
      globalPrompt: globalPrompt ?? this.globalPrompt,
      ignoreGroups: ignoreGroups ?? this.ignoreGroups,
      ignoreArchived: ignoreArchived ?? this.ignoreArchived,
      onlyUnknownContacts: onlyUnknownContacts ?? this.onlyUnknownContacts,
      businessHoursStart: businessHoursStart ?? this.businessHoursStart,
      businessHoursEnd: businessHoursEnd ?? this.businessHoursEnd,
      cooldownMinutes: cooldownMinutes ?? this.cooldownMinutes,
      preventDuplicateReplies: preventDuplicateReplies ?? this.preventDuplicateReplies,
      selectedLanguage: selectedLanguage ?? this.selectedLanguage,
    );
  }
}
