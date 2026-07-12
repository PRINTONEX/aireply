# Development Roadmap — AI Auto Reply App
**Generated:** 2026-07-12
**Current State:** 52% Complete | 25% Production Ready

---

## Milestone 1: Make It Actually Work (Critical Fixes)
**Goal:** Fix all CRITICAL bugs so the app performs at least basic auto-reply
**Estimated Duration:** 3–5 days

### Tasks

#### 1.1 Fix NotificationBridge Initialization (B-01)
- **File:** `lib/main.dart`
- **Action:** Add `NotificationBridge().init();` after `StorageService().init()`
- **Result:** Notifications from Android now reach Flutter and trigger auto-reply

#### 1.2 Wire Home Screen Service Toggle (B-02)
- **File:** `lib/screens/home_screen.dart:125`
- **Action:** Replace `onChanged: (_) {}` with actual service start/stop logic via `NotificationBridge` and `settingsProvider`
- **Result:** Users can enable/disable the service from the UI

#### 1.3 Fix Settings Permission Taps (B-03)
- **File:** `lib/screens/settings_screen.dart:108-122`
- **Action:** Call `NotificationBridge().openNotificationListenerSettings()` and `openBatteryOptimizationSettings()`
- **Result:** Users can navigate to system settings to grant permissions

#### 1.4 Apply Contact Custom Prompt (B-04)
- **File:** `lib/services/reply_engine.dart` — `_buildPrompt()` method
- **Action:** Look up the sender's `customPrompt` from conversations storage and use it in the prompt
- **Result:** Per-contact AI personas actually work

#### 1.5 Fix Analytics Week Calculation (B-05)
- **File:** `lib/providers/app_providers.dart`
- **Action:** Use `DateTime.now().subtract(Duration(days: 7))` and make period filter reactive with `ref.watch()`
- **Result:** Analytics charts show correct data

#### 1.6 Fix PromptManager Controller Bug (B-06)
- **File:** `lib/screens/prompt_manager_screen.dart`
- **Action:** Convert to `ConsumerStatefulWidget`, manage controller in `initState`/`dispose`
- **Result:** Users can actually type in the global prompt field

#### 1.7 Fix Gemini System Prompt (B-07)
- **File:** `lib/services/ai_service.dart`
- **Action:** Use Gemini's `system_instruction` field format instead of prepending as user message
- **Result:** Gemini follows the system prompt correctly

---

## Milestone 2: Security Hardening
**Goal:** Bring the app to a minimum security baseline for beta testing
**Estimated Duration:** 4–6 days

### Tasks

#### 2.1 Encrypt API Keys (SEC-01)
- **Dependencies:** `flutter_secure_storage` or `hive_flutter` with AES cipher
- **Action:** Store API keys in Android Keystore via `flutter_secure_storage`; keep non-sensitive provider metadata in Hive
- **Result:** API keys no longer readable from rooted devices

#### 2.2 Configure Release Signing (SEC-02)
- **Action:** Generate production keystore; configure `signingConfigs` in `build.gradle.kts`; document keystore management process
- **Result:** App can be published to Google Play Store

#### 2.3 Add ProGuard/R8 Rules (TD-18)
- **Action:** Add keep rules for Hive model classes, Dio, and any reflection-using libraries
- **Result:** Release APK does not crash due to code shrinking

#### 2.4 Add network_security_config.xml (SEC-03)
- **Action:** Create `res/xml/network_security_config.xml` allowing cleartext only for localhost
- **Result:** Ollama local connections work without global cleartext permission

#### 2.5 Add Basic Prompt Injection Detection (SEC-04)
- **Action:** Wrap user messages in delimiter syntax in AI prompts; truncate at 1000 characters
- **Result:** Reduces risk of prompt injection attacks

#### 2.6 Encrypt Backup Export (SEC-06)
- **Action:** Password-protect backup JSON before export
- **Result:** Backup files are not readable in plain text

---

## Milestone 3: Feature Completeness
**Goal:** Implement all missing P1 and P2 features
**Estimated Duration:** 10–15 days

### Tasks

#### 3.1 First-Run Onboarding Wizard (TD-28)
- **Action:** Implement 4-step onboarding: grant notification permission → add AI provider → disable battery optimization → enable service
- **Result:** New users can set up the app without confusion

#### 3.2 Notification Message Queue (B-09)
- **Action:** Replace `_isProcessing` boolean with a `Queue<NotificationData>` in `ReplyEngine`
- **Result:** Concurrent notifications are queued and all replied to

#### 3.3 Whitelist / Blacklist Feature
- **Action:** Add whitelist/blacklist models, storage, and screen; add rule check in `reply_engine.dart`
- **Result:** Users can control which contacts receive auto-replies

#### 3.4 Per-App Enable/Disable Toggle
- **Action:** Add per-app settings model; add UI in new "App Configuration" screen; check in `reply_engine.dart`
- **Result:** Users can enable auto-reply only for WhatsApp but not Telegram, etc.

#### 3.5 True Group Chat Detection
- **Action:** Pass Android's `EXTRA_IS_GROUP_CONVERSATION` flag through the native bridge; use it in `reply_engine._checkRules()`
- **Result:** Group chat detection is reliable

#### 3.6 Notification Dismiss After Reply (TD-17)
- **Action:** Connect `dismissNotification()` in `NotificationService.kt` to a MethodChannel call; invoke from `reply_engine.dart` after successful reply
- **Result:** Replied notifications are dismissed automatically

#### 3.7 Persistent Cooldown and Dedup (B-10)
- **Action:** Save cooldown timestamps and replied message hashes to Hive with TTL-based expiry
- **Result:** Cooldown survives app restarts; contacts not spammed after restart

#### 3.8 Manual Reply from App
- **Action:** Add reply button on conversation detail sheet; call `NotificationBridge().sendReply()` directly
- **Result:** Users can send manual replies from within the app

#### 3.9 Working Export Logs (Settings)
- **Action:** Fix `_exportLogs` in `settings_screen.dart` to actually export and share logs
- **Result:** Users can export logs directly from Settings

#### 3.10 File Picker for Backup Import
- **Action:** Replace text-paste dialog with `file_picker` for backup import
- **Result:** Standard UX for backup restore

---

## Milestone 4: AI Engine Enhancement
**Goal:** Make the AI engine more powerful and correct
**Estimated Duration:** 5–7 days

### Tasks

#### 4.1 Fix Ollama API Endpoint
- **File:** `lib/services/ai_service.dart`
- **Action:** Change `/api/generate` to `/api/chat` with proper message format
- **Result:** Ollama responses are conversation-aware

#### 4.2 Remove Duplicate Provider from Fallback List (B-13)
- **Action:** Filter out default provider from enabledProviders list before building fallback chain
- **Result:** Default provider only tried once

#### 4.3 Conversation Context (Multi-Turn AI)
- **Action:** Store last N messages per contact; include them in AI prompts as conversation history
- **Result:** AI gives contextually aware, coherent responses in ongoing conversations

#### 4.4 AI Response Validation
- **Action:** Add basic response validation: check length, detect error indicators, refuse to send empty responses
- **Result:** Prevents sending empty or malformed replies

#### 4.5 Client-Side Rate Limiting
- **Action:** Track API calls per provider per minute; add backoff when approaching limits
- **Result:** Reduces chance of hitting API rate limits

#### 4.6 Token Usage Tracking
- **Action:** Parse `usage` field from API responses; store daily token counts in analytics
- **Result:** Users can monitor their API usage

---

## Milestone 5: Storage Overhaul
**Goal:** Replace the O(n) JSON-blob storage with proper Hive architecture
**Estimated Duration:** 4–6 days

### Tasks

#### 5.1 Split Hive Boxes
- **Action:** Create separate boxes for settings, providers, notifications, conversations, logs, analytics
- **Result:** No cross-contamination, faster per-type access

#### 5.2 Use Individual Box Keys
- **Action:** Store each record under its own key (notification.key, conversation.id) instead of JSON lists
- **Result:** O(1) reads and writes instead of O(n)

#### 5.3 Add Schema Migration
- **Action:** Store schema version in Hive; implement upgrade path for breaking model changes
- **Result:** App upgrades don't corrupt user data

#### 5.4 Add Concurrent Write Protection
- **Action:** Serialize Hive writes using a Mutex or Stream-based queue
- **Result:** No data corruption from concurrent UI + background writes

---

## Milestone 6: UI Polish and Onboarding
**Goal:** Make the app feel premium and professional
**Estimated Duration:** 3–5 days

### Tasks

#### 6.1 Add Google Font
- **Action:** Add `google_fonts` dependency; apply Inter or Outfit font
- **Result:** App looks more premium

#### 6.2 Add Micro-Animations
- **Action:** Add fade/slide animations to notification cards; animate stat counters on home screen
- **Result:** App feels alive and polished

#### 6.3 Add Accessibility Semantic Labels
- **Action:** Add Semantics wrappers to all interactive elements
- **Result:** App is usable with TalkBack

#### 6.4 Add Real-Time Status Indicators
- **Action:** Show live pulse indicator on home screen when service is active and processing
- **Result:** Users know the service is working

#### 6.5 Fix Business Hours Minutes Support (B-12)
- **Action:** Compare minutes in business hours check; store as "HH:mm" not "HH:00"
- **Result:** Business hours are enforced precisely

---

## Milestone 7: Testing and Quality Assurance
**Goal:** Establish test coverage for critical paths
**Estimated Duration:** 5–7 days

### Tasks

#### 7.1 Unit Tests — Reply Engine
- Test: `_checkRules()` with all rule combinations
- Test: Cooldown enforcement
- Test: Duplicate prevention

#### 7.2 Unit Tests — AI Service
- Test: Provider selection logic
- Test: Fallback chain behavior
- Test: Timeout handling

#### 7.3 Unit Tests — Storage Service
- Test: CRUD operations
- Test: Max record limits
- Test: Migration

#### 7.4 Widget Tests — Key Screens
- Test: Home screen service toggle
- Test: AI provider add/edit/delete
- Test: Settings permission taps

#### 7.5 Integration Tests
- Test: Full notification → auto-reply flow with mock Android bridge
- Test: Backup export/import round-trip

#### 7.6 CI/CD Pipeline
- Add GitHub Actions: `flutter analyze`, `flutter test`, APK build on PR

---

## Milestone 8: Production Release
**Goal:** Prepare for Google Play Store submission
**Estimated Duration:** 3–4 days

### Tasks

#### 8.1 App Store Listing
- Screenshots, feature graphic, description, privacy policy

#### 8.2 Privacy Policy Page
- Add in-app privacy policy link (currently a no-op tile in Settings)

#### 8.3 Release APK / AAB Build
- Verify ProGuard rules work
- Run on physical devices (Samsung, Pixel, OnePlus) for compatibility testing

#### 8.4 Play Store Submission
- Submit to internal testing track
- Resolve any Play Store policy issues (especially around notification listener permission)

---

## Estimated Total Timeline

| Milestone | Days | Priority |
|---|---|---|
| M1: Critical Fixes | 3–5 | SHIP BLOCKER |
| M2: Security | 4–6 | SHIP BLOCKER |
| M3: Feature Completeness | 10–15 | P1 |
| M4: AI Enhancement | 5–7 | P2 |
| M5: Storage Overhaul | 4–6 | P1 |
| M6: UI Polish | 3–5 | P2 |
| M7: Testing | 5–7 | P1 |
| M8: Production Release | 3–4 | Final |
| **TOTAL** | **37–55 days** | |

**Recommended order:** M1 → M2 → M5 → M3 → M7 → M4 → M6 → M8
