# Notice 101: implementation plan

Source: `Assessment Brief.pdf` (text, wireframes, mock API table, sample data).
Starting point: a bare template with no notices code (stack, flavors, env bootstrap, theme, `Screen` base class, `assets/mock/notices.json`).

**How to use this plan:** each phase ends with **STOP for review**. A phase is implemented only after its plan is approved, and the next phase starts only after the previous one passes its exit check.

**Phase order:** core → domain → data → presentation → delivery. Data implements the domain's repository interface and maps its DTOs to domain entities, so domain must come before data.

**No real API calls.** Every request is answered locally by a mock. Nothing leaves the device.

**Status:** all phases are implemented, one commit each. Changes made during implementation:
- **Phase 3:** the mock saves every read id, including notices that start as read in the JSON. This behaves the same and is simpler.
- **Phase 4:** the filter chips sit inside the list, not above it. They scroll with it, pull to refresh works over them, and they are hidden while loading, on error and when empty, as in the wireframes.
- **Phase 4:** the error view's Retry reloads the provider instead of calling `refresh()`. Both show the skeleton and reload.

---

## Part A: Architectural decisions

| # | Decision | Why | Brief reference |
|---|---|---|---|
| D1 | **Feature-first Clean Architecture:** `features/notices/{domain,data,presentation}`, plus `core/`, `shared/` and `app/` | Required. Dependencies point inward: presentation → domain ← data. Presentation never imports `data/` | Stack and rules |
| D2 | **Riverpod (with codegen) is the only state management and DI.** No get_it or injectable | Required stack. `injectable_generator` and `riverpod_generator` need clashing `analyzer` versions. Riverpod providers are already lazily cached | Stack and rules |
| D3 | **Composition root in `app/dependencies.dart`.** Domain declares `noticeRepositoryProvider`, which throws until it is overridden. `app/` binds it to the data implementation through `ProviderScope.overrides` | This is the only place that imports both domain and data, so screens stay free of `data/` | "Screens never import the data layer" |
| D4 | **The mock API is a Dio interceptor** (`NoticeMockInterceptor`). It answers the 4 endpoints from `notices.json` and **never calls `handler.next`**, so no request reaches the network. The single `NoticeRemoteDataSource` (Dio) runs for real against it | The brief suggests a Dio mock adapter and lists dio in the stack, so dio does real work. The data source is the same code a real backend would use. Unknown routes get a 404, never pass-through. No extra package is needed | Must have, Mock API |
| D5 | **Remove `DataSourceFactory`** (the empty abstract factory classes in the template) | Under D4 there is one data source, and the flavor only decides whether the interceptor is installed. Keeping the factory would add a pattern with nothing to choose between. **Needs review**, because `CLAUDE.md` documents the factory | (none) |
| D6 | **Flavors:** `development` installs the mock interceptor. `staging` and `production` keep the placeholder `baseUrl` and are not built for this task | "Mock data only. No real API keys" | Stack and rules |
| D7 | **Delays:** GET waits 5 s, and POST (saves) waits 0.5 s. Both are constructor parameters, and tests pass `Duration.zero` | The brief says 5 s in Must have and States, but about 0.5 s in Mock API. 5 s keeps the skeleton visible, as the States section requires. 0.5 s keeps optimistic saves and rollback realistic | Must have, States, Mock API |
| D8 | **Offline means an error.** The interceptor checks `connectivity_plus` and rejects with `DioExceptionType.connectionError` when there is no network | A local mock never fails by itself, but the brief's error test is "turn off the internet, then Retry after reconnecting" | States: Error |
| D9 | **No random errors.** A debug `FailSwitch` makes the next load or save fail exactly once. It is reachable from a debug-only app bar menu (`kDebugMode`) | Shows the error state and the rollback on demand | Data |
| D10 | **Read state:** flags live in memory inside the mock, so the next GET reflects saves. Read IDs are also written to shared_preferences (`notice_read_ids`) and merged when the mock database first loads | The brief asks for both, and read state must survive a restart | Keep the Read State, Must have |
| D11 | **`published_at` uses full ISO timestamps, and the response carries a fixed `server_time`** (already in the template JSON). Relative times are computed against `server_time`, not the device clock | The brief's sample has time of day only, which can't give "Yesterday" or "Mon" as the wireframe shows. A fixed time keeps screenshots stable. The sample notices keep their times of day | Wireframes, Mock API |
| D12 | **Optimistic updates live in an `AsyncNotifier` controller**, not in widget state. A rollback restores only the notices that call changed. Double taps are guarded by `savingIds` (for each notice) and a `markingAll` flag | Testable without widgets, survives rotation, and keeps concurrent edits from undoing each other | Must have |
| D13 | **Filtering happens on the client.** One GET loads all notices. The Unread and category filters and the badge count are derived in memory. The mock still implements `?filter=unread` (and it is tested) | The badge needs the full list anyway, and one source of truth avoids filters disagreeing | Must have, Mock API |
| D14 | **Errors never reach the UI as text.** The UI shows fixed, translated messages for load, refresh, mark-read and mark-all failures | "No raw error" | UI/UX |
| D15 | **Riverpod auto-retry stays off** (already in `Env.bootstrap`) | A failed load shows the error view and Retry at once, instead of retrying silently | States: Error |
| D16 | **Bonus scope:** category chips are **in** (the wireframe shows Exams and Classes). Swipe with undo is **out** (time). The attachment chip is **out** (the data has no links) | "Finishing the core well beats starting everything" | Bonus, Scope |
| D17 | **Each phase ships with its tests.** `test/` mirrors `lib/`, and each layer is tested with the layer below mocked (`mocktail`) | Rollback and persistence bugs are caught in the phase that adds them | Deliverables |
| D18 | **One commit per phase** (core, domain, data, presentation, docs), giving 5 commits | The brief asks for at least 3 meaningful commits | Deliverables |

### Required pubspec dependencies

Everything below is already in the template's `pubspec.yaml`. **No new package is needed** (D4 uses Dio's own `Interceptor`).

| Package | Version | Kind | Why |
|---|---|---|---|
| `flutter_riverpod` | ^3.5.0 | brief-mandated | State management and DI |
| `riverpod_annotation` | ^4.0.8 | brief-mandated | `@riverpod` annotations |
| `go_router` | ^18.2.0 | brief-mandated | Routing (one route, `/`) |
| `dio` | ^5.9.2 | brief-mandated | HTTP client, with the mock interceptor |
| `freezed_annotation` | ^3.1.0 | brief-mandated | Immutable entities, DTOs and state |
| `easy_localization` | ^3.0.8 | brief-mandated | en and bn strings |
| `flutter_localizations` (sdk) | n/a | required by easy_localization | Material and Cupertino delegates |
| `intl` | ^0.20.2 | our choice | Weekday and date formats, Bangla digits in relative times |
| `json_annotation` | ^4.11.0 | our choice | DTO `fromJson`/`toJson` |
| `shared_preferences` | ^2.5.5 | our choice | Read state survives a restart (D10) |
| `connectivity_plus` | ^7.1.1 | our choice | Offline triggers the error state (D8) |

| Dev package | Version | Why |
|---|---|---|
| `build_runner` | ^2.15.0 | Runs the generators |
| `riverpod_generator` | ^4.0.10 | brief-mandated codegen |
| `freezed` | ^4.0.1 | brief-mandated codegen |
| `json_serializable` | ^6.13.2 | DTO codegen (snake_case through `build.yaml`) |
| `mocktail` | ^1.0.5 | Mocks the layer below in tests |
| `flutter_lints` | ^6.0.0 | `flutter analyze` must be clean |
| `flutter_test` (sdk) | n/a | Tests |

### Target tree

```
lib/
├── main_{development,staging,production}.dart   (exists)
├── app/      app.dart, router.dart (exist) · dependencies.dart (extended in data phase)
├── core/
│   ├── env/                    (exists)
│   ├── providers/core_providers.dart   (exists; + connectivity, dioInterceptors)
│   ├── debug/fail_switch.dart          (new, P1)
│   └── helper/relative_time.dart       (new, P1)
├── shared/  theme/app_theme.dart, widgets/screen.dart   (exist)
└── features/notices/
    ├── domain/  entity/ · enum/ · repository/                       (P2)
    ├── data/    models/ · remapper/ · data_source/{remote,mock}/ · repository_impl/   (P3)
    └── presentation/  notices_screen.dart · *_view.dart · providers/ · components/  (P4)
```

---

## Phase 1: Core

**Goal:** shared infrastructure that the notices layers need and that has no notice-specific knowledge.

**Already in the template (do not re-plan):** `Env.bootstrap` (ProviderScope with retry off, EasyLocalization en and bn, SharedPreferences loaded before `runApp`), the flavors, `sharedPreferencesProvider`, `dioProvider`, `AppTheme`, `AppPalette`, `AppSpacing`, `Screen`, `App`, `appRouter`.

### Files

| File | Contents |
|---|---|
| `core/providers/core_providers.dart` | **Add** `@Riverpod(keepAlive: true) Connectivity connectivity(Ref ref) => Connectivity();` **Add** `@Riverpod(keepAlive: true) List<Interceptor> dioInterceptors(Ref ref) => const [];`, overridden in `app/dependencies.dart`. **Change** `dio` to `Dio(...)..interceptors.addAll(ref.watch(dioInterceptorsProvider))`. This way core never imports a feature |
| `core/debug/fail_switch.dart` | `class FailSwitch { bool failNextLoad; bool failNextSave; bool takeLoad(); bool takeSave(); }`. The `take*` methods return the flag and reset it. Exposed through a keepAlive `failSwitchProvider` |
| `core/helper/relative_time.dart` | `String relativeTime(DateTime t, {required DateTime now, required String locale})` |
| `core/data_source_factory/` | **Delete** (D5) |
| `assets/translations/{en,bn}.json` | Add the `time.*` and `debug.*` keys |

### Relative-time rules (`now` = `server_time`)

| Age | en | bn |
|---|---|---|
| < 1 min | Just now | এইমাত্র |
| < 60 min | `{n} min ago` | `{n} মিনিট আগে` |
| Same calendar day | `{n} h ago` | `{n} ঘণ্টা আগে` |
| Previous calendar day | Yesterday | গতকাল |
| < 7 days | Weekday (`DateFormat.E`, e.g. Mon) | Bangla weekday |
| Older | `DateFormat.MMMd` | Bangla equivalent |

In Bangla, numbers use Bangla digits (`NumberFormat` for `bn`). A future timestamp is treated as "Just now".

### Tests
- `test/core/helper/relative_time_test.dart`: every row above, in en and bn, including the midnight edge (23:59 yesterday shows Yesterday, not "h ago").
- `test/core/debug/fail_switch_test.dart`: `take*` returns true once, then false.

### Exit check
`dart run build_runner build` · `flutter analyze` clean · `dart format --set-exit-if-changed lib test` · `flutter test` green · the app still starts on the development flavor.

### Review checklist
- [ ] Is anything in `core/` importing `features/`?
- [ ] Is it agreed to delete `DataSourceFactory` (D5)?
- [ ] Are the relative-time strings acceptable in bn?

**STOP for review.** Commit: `feat(core): fail switch, relative time, connectivity and dio interceptor hooks`

---

## Phase 2: Domain

**Goal:** the pure Dart model and the contract. No Flutter, no Dio, no JSON.

### Files

| File | Contents |
|---|---|
| `domain/entity/notice.dart` | freezed `Notice { String id; NoticeCategory category; String titleEn; String titleBn; String bodyEn; String bodyBn; DateTime publishedAt; bool isRead; }` with `String title(String languageCode)` and `String body(String languageCode)` (bn → Bangla, anything else → English) |
| `domain/entity/notice_feed.dart` | freezed `NoticeFeed { DateTime serverTime; List<Notice> notices; }` |
| `domain/enum/notice_category.dart` | `enum NoticeCategory { classes, exams, general }` |
| `domain/enum/notice_filter.dart` | `enum NoticeFilter { all, unread, exams, classes, general }` with `bool matches(Notice n)` and a translation `labelKey` |
| `domain/repository/notice_repository.dart` | The interface below, and `@Riverpod(keepAlive: true) NoticeRepository noticeRepository(Ref ref) => throw UnimplementedError('Bound in app/dependencies.dart');` |

```dart
abstract interface class NoticeRepository {
  /// Notices newest first, with the server's clock.
  Future<NoticeFeed> getNotices({bool unreadOnly = false});
  Future<void> markRead(String id);
  /// Returns how many notices changed.
  Future<int> markAllRead();
}
```

### Rules
- The domain throws no custom failure types. Any exception means "failed", and presentation maps it to a fixed message (D14).
- The list is ordered newest first. The repository guarantees this, not the UI.

### Tests
- `test/features/notices/domain/notice_filter_test.dart`: `matches` for each value.
- `test/features/notices/domain/notice_test.dart`: `title` and `body` choose by language code and fall back to English.

### Exit check
Same as Phase 1. `grep -rE "package:(flutter|dio)" lib/features/notices/domain` finds nothing except `riverpod_annotation`.

### Review checklist
- [ ] Is the entity shape enough for the card (icon by category, title, meta line, body)?
- [ ] Does `markAllRead` returning a count match `{ updated: n }`?

**STOP for review.** Commit: `feat(notices): domain entity, filter and repository contract`

---

## Phase 3: Data

**Goal:** implement the brief's mock API contract, DTOs, mapping and the repository, then bind them in the composition root.

### Mock API contract (from the brief)

| Call | Returns | Mock behaviour |
|---|---|---|
| `GET /notices` | 200 `{ server_time, notices: [...] }` | All notices, newest first |
| `GET /notices?filter=unread` | 200, same shape | Only `is_read: false` |
| `POST /notices/{id}/read` | 200 `{ id, is_read: true }` | Sets the flag in memory and persists it. Unknown id → 404 |
| `POST /notices/read-all` | 200 `{ updated: <count> }` | Count of notices that were unread before |
| anything else | 404 | Never `handler.next` |

### Files

| File | Contents |
|---|---|
| `data/models/notice_model.dart` | freezed and json DTO matching the JSON keys exactly (snake_case through `build.yaml`). `category` stays a `String` |
| `data/models/notices_response_model.dart` | `{ DateTime serverTime; List<NoticeModel> notices; }` |
| `data/remapper/notice_model_mapper.dart` | `extension on NoticeModel { Notice toEntity(); }`. An unknown category maps to `general`. Also `NoticesResponseModel.toEntity() → NoticeFeed` |
| `data/data_source/remote/notice_remote_data_source.dart` | `NoticeRemoteDataSource(Dio)` with `getNotices({unreadOnly})`, `markRead(id)` and `markAllRead() → int`. Paths exactly as in the brief |
| `data/data_source/mock/notice_mock_interceptor.dart` | `NoticeMockInterceptor extends Interceptor`. Its constructor takes `SharedPreferences`, `Connectivity`, `FailSwitch`, `loadDelay = 5 s`, `saveDelay = 500 ms` and `Future<String> Function() loadJson` (default `rootBundle.loadString('assets/mock/notices.json')`) |
| `data/repository_impl/notice_repository_impl.dart` | `NoticeRepositoryImpl(NoticeRemoteDataSource)`. It maps DTOs to entities and sorts by `publishedAt` descending |
| `app/dependencies.dart` | In development, override `dioInterceptorsProvider` with `[NoticeMockInterceptor(...)]`. Override `noticeRepositoryProvider` with `NoticeRepositoryImpl(NoticeRemoteDataSource(ref.watch(dioProvider)))` |

### `onRequest` order in the interceptor
1. Wait (`loadDelay` for GET, `saveDelay` for POST), so the skeleton shows before an error too.
2. If connectivity is `none`, reject with `DioExceptionType.connectionError` (D8).
3. If `failSwitch.takeLoad()` (GET) or `takeSave()` (POST) is set, reject with a 500 `badResponse` (D9).
4. Load the database once (lazily): parse the JSON, then set `is_read = true` for every id in `prefs.getStringList('notice_read_ids')`.
5. Route and resolve. Writes update memory first, then `prefs.setStringList`.
6. In the GET handler, put the line `// Comment out the next line to see the empty state.` above the line that returns the notices. The brief's empty-state test is "comment out the mock API response".

### Tests (mocktail, `SharedPreferences.setMockInitialValues`, mocked `Connectivity`, zero delays)
- `test/features/notices/data/notice_mock_interceptor_test.dart`, using a real `Dio` with the interceptor:
  - GET returns 12 notices.
  - `?filter=unread` returns only unread ones.
  - After `read`, the next GET shows the notice as read.
  - A new interceptor with the same prefs keeps the read flag (restart).
  - `read-all` returns the right count, and 0 the second time.
  - An unknown id returns 404.
  - Offline gives `connectionError`.
  - The fail switch fails exactly once for load and once for save.
  - An unknown route returns 404.
- `test/features/notices/data/notice_repository_impl_test.dart`: mock the data source. It maps, sorts newest first and passes errors through.
- `test/features/notices/data/notice_model_mapper_test.dart`: an unknown category becomes `general`.

### Exit check
Same as Phase 1. Also, `grep -r "handler.next" lib/features/notices/data/data_source/mock` finds nothing.

### Review checklist
- [ ] Is the Dio interceptor approved over a plain fake class (D4)?
- [ ] Should unread state be persisted as "IDs read by the user" (seeded `is_read: true` stays read)?
- [ ] Should a failed save have **no** in-memory side effects? (Rejection happens before any write.)

**STOP for review.** Commit: `feat(notices): mock API interceptor, DTOs and repository`

---

## Phase 4: Presentation

**Goal:** the three wireframe screens and every required state.

### State

**`providers/notices_controller.dart`** is an `AsyncNotifier<NoticesState>`.

```dart
@freezed
abstract class NoticesState {
  DateTime serverTime; List<Notice> notices;
  Set<String> savingIds;   // default {}
  bool markingAll;         // default false
  int get unreadCount;
}
```

| Method | Behaviour |
|---|---|
| `build()` | `ref.watch(noticeRepositoryProvider).getNotices()` |
| `refresh()` | `ref.invalidateSelf(); await future`. Errors are swallowed here; the screen reads them from `state` |
| `Future<bool> markRead(id)` | No-op (returns `true`) if the notice is already saving, already read or unknown. Otherwise flips it to read and adds it to `savingIds`, then saves. On success it removes the id from `savingIds`. On failure it flips **only that id** back to unread and returns `false` |
| `Future<bool> markAllRead()` | No-op if `markingAll` is set or nothing is unread. It remembers `unreadIds`, flips them, sets `markingAll`, then saves. On failure it restores **only `unreadIds`** |
| `_update` | Guards `ref.mounted`, because a save can finish after the screen is gone |

**`providers/notices_view_state.dart`** is a keepAlive `Notifier<NoticesViewState>` holding `{ NoticeFilter filter; String? openedId; }`, so both survive rotation.
- `select(filter)` sets the filter and clears `openedId`.
- `toggle(id)` opens the notice, or collapses it if it is already open.

**`providers/visible_notices.dart`** is a derived provider: the notices where `filter.matches(n) || n.id == openedId`. The opened notice stays visible under Unread after it is read, and drops out when it is collapsed.

### Screen and views
- `notices_screen.dart`: `NoticesScreen extends Screen`. It builds `NoticesPortraitView` and `NoticesLandscapeView`.
- `notices_portrait_view.dart`: a Scaffold with `NoticesAppBar`, the chips (`Wrap`, as in the wireframe), then `NoticesList`.
- `notices_landscape_view.dart`: the chips in a side panel and the list on the right. Tablets fall back to it (the `Screen` rule).

### Components (`components/`), matching the wireframes

| Component | Spec |
|---|---|
| `notices_app_bar.dart` | The title "Notices" and a **Mark all read** `TextButton`, disabled when `unreadCount == 0` or `markingAll`. A language toggle (`context.setLocale`) and, in `kDebugMode` only, a bug-icon menu: *Fail next load*, *Fail next save* |
| `notice_filter_chips.dart` | `ChoiceChip`s: All, Unread, Exams, Classes, General. Unread carries a `Badge` with `unreadCount`, hidden at 0. The count drops at once on an optimistic read |
| `notice_card.dart` | Leading: a category icon in a tinted rounded square (`AppPalette.tint` / `primaryContainer`). Title, then the meta line `relativeTime · Category`. **Unread:** a trailing "New" text label, a bold title, a thicker primary border, and `Semantics(label: 'Unread, …')`. **Read:** 60 % opacity and a normal weight. **Opened:** `AnimatedSize` shows the full body in place. Tap calls the handler. The whole card is one tap target, at least 48 dp |
| `notices_list.dart` | `RefreshIndicator` around an `AlwaysScrollableScrollPhysics` list, so the empty, caught-up and error views can be pulled too. Maps the states (table below). Owns the tap, mark-all and snackbar flow |
| `notice_skeleton.dart` | 5 rows, each a square plus two bars (as in the wireframe), using `surfaceContainerHighest`. `Semantics(label: 'Loading notices')` |
| `status_view.dart` | An icon in a tinted circle, a title, a message and an optional filled pill button. Used for empty, error, caught up and filtered-empty |

### State mapping in `NoticesList`

| Condition | Shows |
|---|---|
| Loading, no value yet | Skeleton (stays for the 5 s GET) |
| Error, no value | Error view: ⚠ in a red-tint circle, "Couldn't load notices" / "Check your connection and try again.", **Retry** → `refresh()` |
| Data, 0 notices | Empty view: 📢 in a tint circle, "No notices yet" / "New notices from your school show up here" |
| Unread filter, nothing visible | "You're all caught up" / "No unread notices right now" |
| Category filter, nothing visible | "Nothing here yet" |
| Refresh fails while a list is shown | Keep the list, and show a snackbar "Couldn't refresh notices" |

### Interaction flow
- **Tap a notice:** call `toggle(id)`. If it is now open and unread, `await markRead(id)`. On `false`, call `hideCurrentSnackBar()`, then show the snackbar "Couldn't mark as read" with the action **RETRY** → `markRead(id)`.
- **Mark all read:** `await markAllRead()`. On `false`, show the snackbar "Couldn't mark all as read" with **RETRY**.
- Snackbars are floating (already set in the theme). They show only translated text and never `error.toString()`.

### Translations
Add these keys to **both** `en.json` and `bn.json`:
- `notices.{title, mark_all_read, new, unread_label, loading, switch_language, mark_read_failed, mark_all_failed, refresh_failed, retry}`
- `filter.{all, unread, exams, classes, general}`
- `category.{classes, exams, general}`
- `state.{empty_*, caught_up_*, filtered_empty_*, error_*}`

### Theme
Use only `Theme.of(context).colorScheme` and `AppSpacing`. There are no `Color(…)` literals in `features/`. Check both light and dark mode.

### Tests
- `test/features/notices/presentation/notices_controller_test.dart` (a `ProviderContainer` overriding `noticeRepositoryProvider` with a mock):
  - The load gives the right unread count, and refresh works.
  - `markRead` is optimistic: the state is read before the save completes.
  - On a failed save it rolls back only that id.
  - A double tap sends exactly one save.
  - `markAllRead` rolls back only the ids that were unread before.
  - A double tap on mark-all sends one save.
- `test/features/notices/presentation/notices_view_state_test.dart`: `select` clears `openedId`, and `toggle` opens or collapses.
- `test/features/notices/presentation/notices_screen_test.dart`:
  - The skeleton shows while loading.
  - Tapping a card expands it and the badge drops.
  - A failed save shows the snackbar with Retry, and the "New" label comes back.
  - Unread with everything read shows the caught-up view.
  - The error view's Retry reloads.
  - The empty view shows.
  - Rotating keeps the filter and the opened card.
  - A refresh failure keeps the list.

### Exit check
Same as Phase 1, plus manual checks on one phone (development flavor):
- [ ] The skeleton is visible for about 5 s.
- [ ] Empty view (comment out the marked line).
- [ ] Offline gives the error view, and Retry works after reconnecting.
- [ ] *Fail next save* then a tap rolls back and shows the snackbar.
- [ ] Mark all read works, and its rollback works.
- [ ] Caught up.
- [ ] Kill and restart: the read state is kept.
- [ ] en and bn, light and dark, rotation.

### Review checklist
- [ ] Is unread clear without colour (a label, weight, border and semantics)?
- [ ] Does the badge count down at once?
- [ ] Is there no detail route?
- [ ] Is there no raw error text anywhere?
- [ ] Is there no hard-coded user text, and no colour literal?

**STOP for review.** Commit: `feat(notices): notice board UI with optimistic read and rollback`

---

## Phase 5: Delivery

| Item | Action |
|---|---|
| `README.md` | Rewrite for this build: how to run, how to trigger each state, key decisions (Part A), what was cut (D16), what comes next, testing, AI usage summary |
| `CLAUDE.md` | Update the architecture section: the D4 interceptor, D5 (no factory), the new providers |
| `README.md` → *Prompt log* | Every prompt actually used, word for word and in order, with its outcome and what was checked |
| `docs/screenshots/` | Notices, Notice opened, Save failed, Loading, Empty, Error, All caught up, all on one phone |
| `docs/recording.mp4` | A 30 s recording: load, then open, then the badge drops, then rollback, then mark all read |
| Final gate | `flutter analyze` clean, `dart format --set-exit-if-changed lib test` passes, `flutter test` green, at least 3 meaningful commits |

**STOP for review.** Commit: `docs: README, AI usage log, screenshots`
