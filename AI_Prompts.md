# Rebuild guide: raw template → current state with Claude Code

How to rebuild this project from the scaffold commit with Claude Code alone, one prompt group per commit.

> **This is a guide, not a log.** These prompts were written after the fact to show a clean, repeatable path to the current code. They are not a word-for-word record of the prompts actually sent while building it.

| # | Commit | Layer |
|---|---|---|
| 1 | `6590ce7` chore: scaffold Flutter app with dev/staging/prod flavors | raw template |
| 2 | `0776fc2` feat(core): env bootstrap, theme, screen base, fail switch and relative time | core |
| 3 | `250c415` feat(notices): domain entity, filter and repository contract | domain |
| 4 | `ef800f3` feat(notices): mock API interceptor, DTOs and repository | data |
| 5 | `4d9dece` feat(notices): notice board UI with optimistic read and rollback | presentation |
| 6 | `af4220e` docs: README, AI usage log, CLAUDE.md and plan | docs |

## Setup

```bash
git checkout -b rebuild 6590ce7      # the raw template: pubspec, build.yaml, flavors, no lib/
cp "<path>/Assessment Brief.pdf" .   # Claude reads it with @"Assessment Brief.pdf"
flutter pub get
claude
```

**How to work:**
- Start each phase in **plan mode** (Shift+Tab). Read the plan, correct it, then approve.
- Run `/clear` between phases. `docs/PLAN.md` and `CLAUDE.md` carry the context forward.
- End every phase with the same check prompt (below) before you commit.
- You must be able to explain every file (brief: "You must be able to know about every file"). Ask Claude to explain anything you don't follow before you commit.

**Check prompt (reuse after every phase):**

```
Run dart run build_runner build, flutter analyze, dart format --set-exit-if-changed lib test and flutter test. Fix anything that fails, then list what changed and anything you are unsure about.
```

---

## 0. Plan (no commit yet; `docs/PLAN.md` goes into commit 6)

```
Read @"Assessment Brief.pdf" including the wireframes. Write docs/PLAN.md: architectural decisions first (as a table: decision, why, brief reference), then one phase per layer in this order: core, domain, data, presentation, delivery. Each phase lists files, tests, an exit check, a review checklist and ends with STOP for review. List the pubspec dependencies and mark which ones the brief requires. No real API calls. Do not write code yet.
```

```
Make these decisions explicit in the plan: Riverpod codegen is the only DI (no get_it/injectable); the mock API is a Dio interceptor that never calls handler.next; GET waits 5 s and saves wait 0.5 s; offline (connectivity_plus) means an error; a debug FailSwitch fails the next load or save once; read ids persist to shared_preferences; optimistic updates live in an AsyncNotifier with per-notice rollback and double-tap guards; filtering is client-side; no raw error text in the UI.
```

```
Create CLAUDE.md for this repo: commands (build_runner, flavors, test, analyze, format), the folder rules (features/<name>/{data,domain,presentation}, screens never import data/, core never imports a feature), "all user text in assets/translations/{en,bn}.json", "colours and spacing from shared/theme/app_theme.dart" and the testing conventions.
```

---

## 1. Raw template → `6590ce7`

Already done if you checked out `6590ce7`. To create it from nothing:

```
Create a Flutter app named notice_101 with application id com.notice101.app and development (.dev), staging (.stg) and production flavors on Android and iOS. Add to pubspec: flutter_riverpod, riverpod_annotation, go_router, dio, freezed_annotation, json_annotation, easy_localization, flutter_localizations, intl, shared_preferences, connectivity_plus; dev: build_runner, riverpod_generator, freezed, json_serializable, mocktail, flutter_lints. Add build.yaml so json_serializable uses snake_case with explicit_to_json. Declare assets/mock/ and assets/translations/. Add .vscode launch configs for each flavor. No lib code yet beyond what flutter create needs.
```

```
Commit with message "chore: scaffold Flutter app with dev/staging/prod flavors"
```

---

## 2. Core → `0776fc2`

```
Implement phase 1 of docs/PLAN.md, plus the app shell:
- lib/main_{development,staging,production}.dart and core/env/ (AppEnvironment, one config per flavor). Env.bootstrap loads SharedPreferences, wraps the app in a ProviderScope with retry disabled and the overrides from app/dependencies.dart, and in EasyLocalization (en, bn, fallback en).
- app/app.dart (MaterialApp.router, light and dark theme, locales), app/router.dart (go_router, one route /), app/dependencies.dart (empty overrides for now).
- shared/theme/app_theme.dart: palette from the brief (#0891B2, #E6F6FA, #0F2530, #E5484D), AppSpacing, light and dark ThemeData, floating snackbars.
- shared/widgets/screen.dart: an abstract Screen that picks portrait, landscape or tablet view from the window's width and height (Material 3 size classes), never the aspect ratio. Tablet falls back to landscape, then portrait.
- core/providers/core_providers.dart: keepAlive providers for SharedPreferences (overridden at bootstrap), Connectivity, dioInterceptors (empty list, overridden in app/) and Dio, which adds those interceptors, so core never imports a feature.
- core/debug/fail_switch.dart: failNextLoad / failNextSave with takeLoad() / takeSave() that return the flag once and reset it.
- core/helper/relative_time.dart: relative time against a given now, in en and bn (Bangla digits), following the table in the plan.
- assets/mock/notices.json: 12 notices in en and bn from the brief's sample, with full ISO published_at timestamps and a fixed server_time.
- assets/translations/{en,bn}.json with app_title, time.* and debug.* keys.
- A placeholder features/notices/presentation/notices_screen.dart and empty data/ and domain/ folders.
Tests: fail_switch_test, relative_time_test (every row, both languages, the midnight edge) and screen_test for the layout rules.
```

```
Check that nothing in lib/core imports lib/features, and that the development flavor builds: flutter build apk --flavor development --target lib/main_development.dart
```

Run the check prompt, then:

```
Commit with message "feat(core): env bootstrap, theme, screen base, fail switch and relative time"
```

---

## 3. Domain → `250c415`

```
Implement phase 2 of docs/PLAN.md, the domain layer, in lib/features/notices/domain:
- entity/notice.dart: freezed Notice (id, category, titleEn, titleBn, bodyEn, bodyBn, publishedAt, isRead) with title(languageCode) and body(languageCode) that fall back to English.
- entity/notice_feed.dart: freezed NoticeFeed (serverTime, notices).
- enum/notice_category.dart: classes, exams, general.
- enum/notice_filter.dart: all, unread, exams, classes, general, with matches(Notice) and a labelKey for translations.
- repository/notice_repository.dart: abstract interface getNotices({unreadOnly}), markRead(id), markAllRead() returning the count, plus a keepAlive noticeRepositoryProvider that throws until it is bound in app/dependencies.dart.
No Flutter, Dio or JSON imports in domain. Tests: notice_test and notice_filter_test.
```

```
grep lib/features/notices/domain for package:flutter and package:dio and confirm it finds nothing.
```

Run the check prompt, then:

```
Commit with message "feat(notices): domain entity, filter and repository contract"
```

---

## 4. Data → `ef800f3`

```
Implement phase 3 of docs/PLAN.md, the data layer, in lib/features/notices/data:
- models/: freezed + json DTOs NoticeModel and NoticesResponseModel matching the JSON keys (snake_case via build.yaml); category stays a String.
- remapper/notice_model_mapper.dart: toEntity() for both; an unknown category maps to general.
- data_source/remote/notice_remote_data_source.dart: Dio calls for the brief's 4 endpoints: GET /notices, GET /notices?filter=unread, POST /notices/{id}/read, POST /notices/read-all.
- data_source/mock/notice_mock_interceptor.dart: NoticeMockInterceptor. In order: wait (5 s for GET, 500 ms for POST, both constructor params), reject with connectionError when Connectivity reports none, reject with a 500 once when the FailSwitch is set, lazily load notices.json and merge read ids from shared_preferences key notice_read_ids, then route. Writes update memory first, then prefs. Unknown routes and ids get a 404. Never call handler.next. Put a "Comment out the next line to see the empty state." comment above the line that returns the notices.
- repository_impl/notice_repository_impl.dart: maps DTOs to entities and sorts newest first.
- app/dependencies.dart: in development, override dioInterceptorsProvider with the mock interceptor, and bind noticeRepositoryProvider to NoticeRepositoryImpl(NoticeRemoteDataSource(dio)).
Tests: run a real Dio with the interceptor (zero delays, SharedPreferences.setMockInitialValues, mocked Connectivity) for every case in the plan, including restart persistence, read-all count, offline, the fail switch firing once, and 404s. Also repository and mapper tests with mocktail.
```

```
Confirm there is no handler.next in the mock interceptor and that nothing outside lib/app imports features/notices/data.
```

Run the check prompt, then:

```
Commit with message "feat(notices): mock API interceptor, DTOs and repository"
```

---

## 5. Presentation → `4d9dece`

```
Implement phase 4 of docs/PLAN.md, the presentation layer, matching the wireframes in @"Assessment Brief.pdf":
- providers/notices_controller.dart: an AsyncNotifier holding the notices, savingIds, markingAll and unreadCount. markRead(id) and markAllRead() are optimistic, roll back only the ids they changed on failure, return false on failure, ignore double taps, and check ref.mounted before updating.
- providers/notices_view_state.dart: a keepAlive notifier for the filter and openedId, so both survive rotation. select(filter) clears openedId; toggle(id) opens or collapses.
- providers/visible_notices.dart: the filtered list, where the opened notice stays visible until it is collapsed.
- NoticesScreen extends Screen and returns NoticesPortraitView or NoticesLandscapeView (chips in a side panel).
- components/: app bar with Mark all read, a language toggle and a kDebugMode-only menu for the fail switch; filter chips with an unread badge on Unread; a notice card that shows unread without colour alone (a "New" label, bold title, thicker border, semantics label), fades read items, and expands in place with AnimatedSize; a 5-row skeleton; a reusable status view for empty, error with Retry, all caught up and filtered empty; a list with pull to refresh that owns the tap and snackbar flow.
- Failed saves show a snackbar "Couldn't mark as read" with RETRY. Never show raw error text.
- Add every new string to both en.json and bn.json. Colours and spacing come only from the theme. Check light and dark mode.
Tests: controller (optimistic read, rollback of only that id, double tap sends one save, mark-all rollback), view state, and screen widget tests (skeleton, expand and badge drop, failed save snackbar, caught up, error Retry, empty, rotation, refresh failure keeps the list). Widget tests pump EasyLocalization inside tester.runAsync.
```

```
Check that presentation never imports data/, that there are no Color( literals or hard-coded user strings in lib/features, and build the development APK.
```

On a phone, check each state yourself (development flavor): the skeleton for 5 s, empty (comment out the marked line), offline error with Retry, the debug fail-next-save rollback, mark all read, all caught up, read state after a restart, en/bn, light/dark, rotation.

Run the check prompt, then:

```
Commit with message "feat(notices): notice board UI with optimistic read and rollback"
```

---

## 6. Docs → `af4220e`

```
Write README.md for the finished app: how to run (flavors, build_runner), how to trigger each state (loading, empty, error, rollback, caught up), the architecture and data flow, key decisions from docs/PLAN.md, what was cut and why, what I would do with more time, how it is tested, slots for screenshots in docs/screenshots/ and docs/recording.mp4, and a short AI usage section. Update CLAUDE.md and docs/PLAN.md to match the code, marking any changes made during implementation.
```

```
Write AI_PROMPTS.md: every prompt I sent in this project, word for word and in order, each with what it produced and what was checked.
```

Run the check prompt, then:

```
Commit with message "docs: README, AI usage log, CLAUDE.md and plan"
```

Then add the screenshots and the 30-second recording, which have to be taken on a phone.
