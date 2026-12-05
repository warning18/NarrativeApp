# Security review: NarrativeApp (read-only)

Date: 5 December 2026. Tree reviewed: branch `claude/qa-unify` (tracks `origin/main`), `pubspec.yaml` version 2.10.165+1246.
Nothing in the repository was edited and no external service was contacted. No secret value appears in this report.

## Summary

No Critical finding. No live secret was found in the tree or in the reachable git history.
The two things worth acting on first:

1. The release signing key is given to every pull-request build (H1).
2. The updater makes every player hold a GitHub token, stored in plain text, and the only token the app asks for is a read-and-write one (M1).

| # | Severity | Finding | Owner |
|---|---|---|---|
| H1 | High | Release keystore and its passwords are exposed to every PR run of the `apk` job, alongside mutable-tag third-party actions | Manager |
| M1 | Medium | GitHub token (read and write on the repo) and ElevenLabs key stored in plain SharedPreferences, included in Android backups; the updater needs that token | Core, Manager |
| M2 | Medium | Release build silently falls back to the debug key, also on `main`; the updater has no check of its own | Manager, Core |
| M3 | Medium | Third-party actions pinned by tag, one of them with `contents: write` on `main` | Manager |
| M4 | Medium | Nothing in the repo enforces review before a merge ships to every device (CODEOWNERS advisory, "no review pass") | Manager |
| L1 | Low | Release asset name used as a file path without sanitising | Core |
| L2 | Low | Update download has no timeout, size cap or cleanup | Core |
| L3 | Low | ElevenLabs voice id used as a folder name; "delete recordings" removes that folder recursively | Core |
| L4 | Low | Branch name put unencoded into a GitHub API URL | Core |
| L5 | Low | `open_filex` adds three media permissions and a whole-filesystem FileProvider | Manager |
| L6 | Low | Published releases can be overwritten (same tag, same asset name) | Manager |
| L7 | Low | Secret scan gaps (see section 1) | Manager |
| L8 | Low | Gradle wrapper download has no checksum | Manager |
| L9 | Low | `format.yml` can push straight to the branch it is run on, `main` included | Manager |
| L10 | Low | PixelLab key passed on the `curl` command line | Manager (tool), Art |
| I1-I7 | Info | See "Info" below | |

---

## Findings

### H1 (High) Release keystore is available to every pull-request build

- **Where:** `.github/workflows/build_apk.yml:136-186` (job `apk`), triggers at lines 3-7.
- **Evidence:** the job sets `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` in job-level `env` (lines 138-148), so every step sees them. The job runs on `pull_request` as well as `push`. "Decode release keystore" (line 179-181) has no `github.event_name == 'push'` condition. Steps in the same job: `subosito/flutter-action@v2` (third party, tag), `actions/cache@v6`, `flutter pub get`, the Gradle build, and whatever the PR's own `android/` and `pubspec.yaml` say to run.
- **Attack:** GitHub passes secrets to `pull_request` runs whose branch is in the same repository (all eight sessions' branches are). So anything that can open a PR, or that runs inside that job, can read the keystore and its passwords: a session that follows an injected instruction, a changed `build.gradle.kts` or Gradle plugin in a PR, a compromised pub or Maven dependency executed at build time, or a re-pointed `v2` tag of the Flutter action. Log masking does not stop exfiltration over the network. With the key an attacker can sign an APK that Android accepts as an update of the real app; the key cannot be rotated without every player reinstalling.
- **Not verified:** whether these four secrets are set in the repository (GitHub settings are not visible from here). If they are not set, see M2 instead.
- **Fix (Manager):**
  1. Sign only on `push` to `main`: move the four secrets from job `env` to the `env` of the decode and build steps, and add `if: github.event_name == 'push'` to both the decode step and the `ANDROID_KEYSTORE_PATH` expression. PR builds then use the debug key, which is enough for a build check.
  2. Better: put the secrets in a GitHub Environment (`release`) restricted to the `main` branch, and build the signed APK in a job that declares `environment: release`.
  3. Pin every action in that job to a commit SHA (see M3).
  4. Delete the decoded keystore at the end of the job (`if: always()`).

### M1 (Medium) Tokens stored in plain text, included in backups; the updater depends on a write-capable token

- **Where:** `lib/providers/github_push_provider.dart:10,23-38` (pref key `github_pat`); `lib/providers/voice_settings_provider.dart:5,61,84-87` (pref key `elevenlabs_api_key`); `lib/screens/settings_screen.dart:919-931` (update check refuses to run without the token); `lib/l10n/app_strings.dart:10744-10748` (the UI asks for "Contents: Read and write on this repo"); `android/app/src/main/AndroidManifest.xml:6-9` (no `android:allowBackup`, no `dataExtractionRules`, so backup is on by default).
- **Evidence:** both values are written with `SharedPreferences.setString`, which is an unencrypted XML file in the app's data folder. The same single token field serves the updater (read) and the in-app editor's push (write). Because the repository is private, a player cannot update without one.
- **Attack:** someone who gets the app's data: a Google cloud backup or device-to-device transfer of the phone, a rooted or malware-infected phone, a lost unlocked phone. They get a token that can create branches and commits on the repository. Combined with H1 that reaches the signing key; if `main` has no branch protection it reaches a published release directly. The ElevenLabs key lets them spend the owner's credits. Every extra tester who is given a token widens this.
- **Fix:**
  - **Core:** store both values with the Android Keystore (`flutter_secure_storage` or equivalent) and migrate then delete the old pref keys. Split the token in two: an "updates" token (fine-grained, this repository only, Contents: read-only) and the editor's write token, and say so in the two labels.
  - **Manager:** add `android:allowBackup="false"` (or a `dataExtractionRules` file that excludes `shared_prefs`) to the manifest. Consider publishing the APKs from a small public releases-only repository, so the updater needs no token at all; that removes the main reason a token sits on players' phones.

### M2 (Medium) Debug-key fallback on `main`, and the updater trusts whatever the release holds

- **Where:** `android/app/build.gradle.kts:37-58` (falls back to `signingConfigs.getByName("debug")`); `.github/workflows/build_apk.yml:139-144,183-186` (documented fallback, no failure on `push`); `lib/providers/update_checker.dart:104-193`.
- **Evidence:** the updater fetches `releases/latest` over HTTPS from a hardcoded owner and repository (lines 12-15), downloads the first asset whose name ends in `.apk` (39-46) and hands it to the system installer (187-193). It checks no hash, no signing certificate and no asset name. The only protection against a substituted APK is Android's own rule that an update must carry the same signing certificate and a version code that is not lower.
- **Why it matters:** that rule is sound only while every release is signed with the one stable key. If the secrets are ever missing or renamed, CI still goes green and publishes a debug-signed APK from `main`. Players then see an install failure (best case), or are told to uninstall and reinstall, which loses their saves and trains them to accept an APK with a different signature: exactly what the signature rule exists to stop. A first install has no protection at all beyond TLS and GitHub.
- **Version comparison (checked):** `isNewerVersion` (lines 72-91) requires strictly greater, so the app never offers an older tag; a non-numeric part parses as 0 and is treated as older. A release whose tag is higher than its real content cannot downgrade the app either, because Android refuses a lower `versionCode` (`+1246`, from `pubspec.yaml`). No downgrade path found.
- **Redirects (checked):** the asset request follows redirects (the API answers with a redirect to GitHub's object store). Dart's `HttpClient` does not forward `Authorization` to a different host, so the token is not sent to the redirect target. A redirect or tampered response would need a broken TLS session; there is no certificate override anywhere in the app.
- **Fix:**
  - **Manager:** on `push` to `main`, fail the `apk` job when `ANDROID_KEYSTORE_BASE64` is empty. Add a step that prints the APK's signing certificate SHA-256 (`apksigner verify --print-certs`) and fails when it differs from a pinned value kept in the workflow.
  - **Core:** in `checkForUpdate`, accept only the exact asset name `app-release.apk`; read the asset's `digest` field (`sha256:...`) from the API response and compare it with the SHA-256 of the downloaded file before calling `installUpdate`. This catches a truncated or corrupted download; the signature check stays Android's.

### M3 (Medium) Third-party actions pinned by tag

- **Where:** `.github/workflows/build_apk.yml:49` (`gitleaks/gitleaks-action@v3`), `:69,113,160` and `format.yml:22`, `.github/actions/build-ios/action.yml:16` (`subosito/flutter-action@v2`), `build_apk.yml:236` (`softprops/action-gh-release@v3`).
- **Attack:** whoever controls one of those repositories (or steals its maintainer's token) moves the tag. `softprops/action-gh-release` runs in the `build` job with `contents: write` on `main` (lines 203-206): it could replace the release asset or push commits. `subosito/flutter-action` runs beside the signing secrets (H1) and, in `format.yml`, with `contents: write`.
- **Fix (Manager):** pin each third-party action to a full commit SHA with the version in a comment; Dependabot (`.github/dependabot.yml:17-20`, already set up for `github-actions`) keeps SHA pins up to date. Narrow the `build` job: `contents: write` only in a separate `release` job that runs on `push`, so PR runs of `build` hold a read-only token.

### M4 (Medium) No enforced gate between a merge and every player's phone

- **Where:** `.github/CODEOWNERS:1-4` (says itself it is advisory without a branch protection rule); `CLAUDE.md` ("No review pass", every push to `main` publishes a release); `build_apk.yml:234-241`.
- **Attack:** a session that acts on injected text (a web page, a tool result, an issue), or a stolen token (M1), lands a change on `main`. CI signs it and marks it `latest`; the updater offers it. Nobody reads the diff.
- **Not verified:** the branch protection and rulesets on GitHub.
- **Fix (Manager):** a ruleset on `main`: no direct pushes, required status check `build`, merges only by the owner's account or the manager's. A second ruleset protecting `.github/**`, `android/**` and `.claude/**` so a change there needs the owner. Put the publish step behind a GitHub Environment with the owner as required reviewer if a manual release click is acceptable.

### L1 (Low) Release asset name used as a file path

- **Where:** `lib/providers/update_checker.dart:132,166`; same pattern for exports in `lib/utils/export_utils.dart:24` and `lib/screens/playthrough_simulator/sim_export.dart:14` (those names are constants in the app).
- **Evidence:** `File('${dir.path}/${info.fileName}')`, with `fileName` taken from the API's `asset['name']`.
- **Attack:** needs a hostile API response (GitHub replaces path separators in asset names, so in practice someone with release rights could not do it either). A name with `../` would write inside the app's own sandbox, for example over a save.
- **Fix (Core):** keep only the last path segment and allow `[A-Za-z0-9._-]`, or always write `narrative_app_update.apk` / `.ipa`.

### L2 (Low) Update download: no timeout, no size cap, no cleanup

- **Where:** `lib/providers/update_checker.dart:153-176`.
- **Evidence:** `http.Client().send(request)` without `.timeout`, the client is never closed, the stream is written without a limit, and old downloads stay in the cache folder. A partial file is not installed (an error aborts before `installUpdate`).
- **Fix (Core):** timeout on the request and on stream inactivity, refuse above a fixed size (for example 300 MB), delete the file after handing it over or at next start, close the client.

### L3 (Low) Voice id used as a folder name

- **Where:** `lib/providers/elevenlabs_tts_provider.dart:150-154,239-242`; `lib/providers/voice_settings_provider.dart:72-75`; `lib/widgets/elevenlabs_voice_settings.dart:115,203-229`.
- **Evidence:** the voice id is free text from Settings, only trimmed. It becomes `Directory('<documents>/narration/$voiceId')`, and `deleteVoice` deletes that folder recursively. A value of `..` or `../..` points at the documents folder or the app's data folder, where the saves are. In the request URL the id is correctly encoded (`Uri.encodeComponent`, line 45).
- **Attack:** only the player, on their own data (a pasted value, or one suggested by someone else). Result: all saves and settings deleted.
- **Fix (Core):** accept only `^[A-Za-z0-9]{1,64}$` in `setVoiceId`; fall back to the default otherwise.

### L4 (Low) Branch name unencoded in an API URL

- **Where:** `lib/providers/github_push_provider.dart:150` (`?ref=$branchName`), name typed at `lib/screens/settings_screen.dart:818-852`.
- **Evidence:** a name containing `&` or `#` changes the query. It only affects the player's own request with their own token. The JSON bodies are built with `json.encode` (safe).
- **Fix (Core):** `Uri.https('api.github.com', path, {'ref': branchName})`, and validate the name against git's ref rules before the first call.

### L5 (Low) Permissions and provider added by `open_filex`

- **Where:** `pubspec.yaml` (`open_filex: ^5.0.0`, locked 5.0.0); the plugin's manifest declares `READ_EXTERNAL_STORAGE` (to SDK 32), `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO`, `READ_MEDIA_AUDIO`, and a FileProvider whose paths include `root-path "."`.
- **Evidence:** these merge into the release manifest. The app only opens files in its own cache folder, for which the plugin asks no permission. The provider is not exported and grants read on one URI at a time, so it is not directly reachable.
- **Fix (Manager, with Core):** remove the four permissions in `android/app/src/main/AndroidManifest.xml` with `tools:node="remove"`; override the provider's paths with a file that lists only `cache-path`.
- **Not verified:** the merged manifest of a real release APK (no build was run).

### L6 (Low) Releases can be overwritten

- **Where:** `.github/workflows/build_apk.yml:234-241`; `CLAUDE.md` "Versions, changelog and releases" describes the effect.
- **Evidence:** a second push with the same `pubspec.yaml` version replaces the asset of the existing tag. A published version is therefore not a fixed artefact, and a later change can silently replace what a tag points to.
- **Fix (Manager):** fail the job when the tag already exists (one `gh api` call before publishing), or turn on immutable releases in the repository settings.

### L7 (Low) What the secret scan misses

- **Where:** `.github/workflows/build_apk.yml:25-51`. No `.gitleaks.toml` in the repository, so the default rules apply.
- **What it checks:** on a PR, the commits of that PR; on a push to `main`, the pushed commits. Text content, known token formats and some entropy rules.
- **What it misses:**
  - branches pushed but never opened as a PR (the workflow runs only on `main` and on PRs to `main`); with over a thousand remote branches this is the main gap. A secret pushed there is already on GitHub when the PR scan first sees it.
  - binary files: a committed `.jks`, `.keystore` or `.p12` is not text. `.gitignore:47-49` blocks the usual names but a renamed file passes.
  - keys with no recognisable format (a PixelLab key, a keystore password, a base64 keystore pasted under a neutral name).
  - anything outside git: PR and issue text, workflow logs, artefacts, the APK itself.
  - detection is after the fact: a failing scan does not remove the secret from history.
- **Fix (Manager):** turn on GitHub push protection (secret scanning) for the repository if the plan allows it; add `push: branches: ['**']` for the `secret-scan` job only (or a weekly scheduled full-history scan); add a CI step that fails on any tracked file matching `*.jks|*.keystore|*.p12|*.pem|key.properties` by content type, not name.

### L8 (Low) Gradle wrapper without checksum

- **Where:** `android/gradle/wrapper/gradle-wrapper.properties` (no `distributionSha256Sum`).
- **Fix (Manager):** add the checksum of `gradle-9.3.1-all.zip`.

### L9 (Low) `format.yml` writes to the branch it runs on

- **Where:** `.github/workflows/format.yml:11-12,32-44`.
- **Evidence:** `contents: write`, `git add -A` then `git push`, started by hand on any branch. Run on `main` it commits without a PR (such a push does not start `build_apk.yml`, so it does not publish). `git add -A` would also commit anything `flutter pub get` left untracked.
- **Fix (Manager):** refuse to run on `main` (`if: github.ref != 'refs/heads/main'`), and `git add -u` instead of `-A`.

### L10 (Low) PixelLab key on the command line

- **Where:** `tool/pixellab_client.py:25,29-36`.
- **Evidence:** the key comes from the `PIXELLAB_API_KEY` environment variable (default is the literal word "placeholder"; in cloud sessions the proxy injects the real credential) and is passed to `curl` as `-H "Authorization: Bearer ..."`, so on a shared machine it is visible in the process list. `subprocess.run` gets a list, no shell: no injection. The URL is a fixed HTTPS constant. The key is never written to disk or printed.
- **Fix (Manager owns `tool/`; Art uses it):** pass the header through `curl -H @-` on stdin or use `urllib.request`.

### Info

- **I1 Edit mode ships to every player.** `lib/providers/app_mode_provider.dart:14` starts in `AppMode.edit`; the main menu and Settings switch to it freely (`lib/screens/main_menu_screen.dart:277`, `lib/screens/settings_screen.dart:101-113`). It opens the data editor, the story editor, the Fight Lab (`lib/screens/play_screen.dart:133`), the VFX gallery, the playthrough simulator and the GitHub push (`settings_screen.dart:689-783`). In a single-player offline game this is a cheat surface, not a vulnerability: there is no server, leaderboard or purchase to protect. The one security-relevant part is the token field (M1). If the game is ever shared more widely, hide edit mode behind a build flag (`bool.fromEnvironment`).
- **I2 Manifest leftovers.** `android:label="Narrative Data App v1.56.0"` (`AndroidManifest.xml:8`) is stale; `applicationId` is still `com.example.narrative_data_app` (`build.gradle.kts:19`), a namespace anyone may also use. Changing the id forces a reinstall, so decide before sharing wider.
- **I3 iPhone build.** `.github/actions/build-ios/action.yml:16-19` sets up Flutter without `flutter-version` (unpinned, unlike the other jobs). The IPA is unsigned by design. `ios/Runner/Info.plist` has no ATS exception and no URL scheme.
- **I4 macOS.** The release entitlements hold only the sandbox; the debug/profile ones add `network.server` and JIT (Flutter template defaults). Not shipped.
- **I5 `toJSON(needs)` in a `run` line** (`build_apk.yml:211`): the jobs declare no outputs, so no attacker-controlled text reaches the shell. Prefer passing it through `env:` anyway.
- **I6 Feedback notes loader** (`lib/feedback/feedback_notes.dart:165-174`) catches only `FormatException`; valid JSON that is not a list throws a `TypeError` from the constructor's future. Local data only, so robustness, not security. Owner of the file: UX or Core as the manager decides (`lib/feedback/` is not in the ownership table).
- **I7 Dependencies.** All 78 locked packages are `hosted` on pub.dev; no `git` or `path` source. Direct dependencies use caret ranges with `pubspec.lock` committed, and CI pins Flutter 3.47.9. `pubspec.yaml` description ("AI-assisted generation") is stale; the Gemini code was removed (only a placeholder constant in the first commit, see section 1).

---

## Coverage: what was checked and found sound

**1. Secrets**
- Tree: searched for `ghp_`, `github_pat_`, `gho_`, `AKIA`, `AIza`, `sk-`/`sk_` keys, Slack tokens, `-----BEGIN ... PRIVATE KEY`, quoted `api_key|secret|password|token` assignments, `xi-api-key`, `PIXELLAB`. No hit with a real value.
- History: the same patterns with `git log --all -p -G` over all refs (6,140 commits, 1,051 refs, 9 September to 5 December 2026). Two commits match the generic assignment pattern (`7540a4b5c`, `ffed18f0b`): both are `_geminiApiKey` holding a `YOUR_...` placeholder, not a key.
- No file named `*.jks`, `*.keystore`, `*.p12`, `*.pem`, `*.key`, `*.env`, `key.properties`, `local.properties`, `google-services*` was ever added in any reachable commit. `android/local.properties` exists on disk but is untracked.
- `.gitignore:44-49` ignores `android/key.properties`, `*.keystore`, `*.jks`.
- The clone reports itself shallow; the first commit is reachable, but a commit outside the fetched refs could not be searched.

**2. Updater** (`lib/providers/update_checker.dart`, `lib/screens/settings_screen.dart:919-1050`)
- HTTPS only; owner and repository are compile-time constants; the user confirms before download; started only by a button (no background check).
- Strict version comparison; no downgrade path (see M2).
- `REQUEST_INSTALL_PACKAGES` is the only extra permission it needs (`AndroidManifest.xml:5`), and the install is confirmed by the system installer.

**3. Feedback** (`lib/feedback/feedback_notes.dart`, `feedback_ui.dart`)
- Nothing leaves the device by itself: notes are saved in SharedPreferences (`feedback_notes_v1`) and "Copy all" puts Markdown on the clipboard (`:426-427`). No network call, no token, no GitHub issue creation, no screenshot.
- Content (`:327-423`): the comment, app version and build, time, screen class name, language, screen size, text scale, theme, and on Tower screens the run's seed, floor, calling, people, health, coins, switches; in a fight, Core's fight snapshot. No device model, no account, no identifier, no save file, no token.
- The comment is the player's own text pasted by the player; the only injection is Markdown into whatever they paste it into.

**4. Network**
- Every call in `lib/`: `api.github.com` (`update_checker.dart:15,151`; `github_push_provider.dart`), a release asset URL returned by that API, `api.elevenlabs.io` (`elevenlabs_tts_provider.dart:43-47`). All HTTPS.
- No `badCertificateCallback`, no custom `HttpClient` or `SecurityContext`, no WebView, no `url_launcher`, no sockets. No cleartext setting anywhere.
- Error messages shown to the player contain status codes or ElevenLabs's own text, never a key.

**5. Android config**
- Permissions in the app's manifest: `INTERNET`, `REQUEST_INSTALL_PACKAGES`. One exported component, `MainActivity`, with only the launcher filter. No deep link, no custom scheme, no provider, receiver or service of the app's own. `MainActivity.kt` is the empty Flutter activity; no MethodChannel.
- No `android:debuggable`, no `usesCleartextTraffic`, no network security config (defaults are safe at the Flutter target SDK). `minSdk`/`targetSdk` come from Flutter 3.47.9's defaults. Minification is Flutter's release default.
- Signing: see H1 and M2. Backup: see M1.

**6. Local data**
- Saves, settings, edited game data and Tower progress are in SharedPreferences; recordings under the app's documents folder; exports and the update in the cache folder. Nothing on shared storage.
- No import path from outside the app: no file picker, no clipboard read, no intent handling. The only parsed outside data are GitHub's and ElevenLabs's HTTPS responses. The "Import" dialogs in edit mode parse text the player types (`lib/screens/game_db_list_screen.dart:367,415`), inside `try/catch`.
- Save and data loaders catch broad errors and fall back (`lib/gamedata/game_db_repository.dart:28-41`, `lib/providers/player_session_provider.dart:233-244`, `lib/providers/save_game_provider.dart:91-102`); an unreadable session is kept aside, not deleted.

**7. CI and supply chain**
- Triggers: `push` to `main`, `pull_request` to `main`, and two `workflow_dispatch`. No `pull_request_target`, no `workflow_run`, no `issue_comment`.
- Workflow-level `permissions: contents: read`; extra scopes only on `secret-scan` (`pull-requests: read`) and `build` (`contents: write`).
- No `${{ github.event.* }}` text (titles, branch names, bodies) reaches a `run` step. The interpolated values are `github.event_name`, `matrix.shard` and `toJSON(needs)`.
- The `test` and `checks` jobs run PR code with a read-only token and no secrets.
- The release step runs only on `push`; the APK comes from the same run's artefact.
- Dependabot covers `pub` and `github-actions` weekly.

**8. `.claude/`, `tool/`, `tools/`**
- `.claude/` holds ten skill files (Markdown), no settings, hooks or MCP config. None tells a session to fetch or run remote code; each restates that only the manager merges.
- `tool/*.py`, `tools/*.py`: no `shell=True`, `os.system`, `eval`, `exec`, `pickle`, or download-and-run. The only network use is `tool/pixellab_client.py` (L10).

**9. Debug surfaces and logging**
- No `print`, `debugPrint` or `developer.log` in `lib/`; no `kDebugMode` or `fromEnvironment` switch. The only test hook is `FLUTTER_TEST` in `lib/providers/tutorial_provider.dart:132`, which a player cannot set.
- Edit mode: see I1.

## What could not be checked

- GitHub settings: whether the four signing secrets exist, branch protection or rulesets on `main`, who has access, default `GITHUB_TOKEN` permissions, secret scanning and push protection, immutable releases.
- A published APK: its merged manifest, its signing certificate, whether past releases share one certificate.
- Advisories for the locked packages and the existence or integrity of the action versions named in the workflows (no network use in this review).
- Results of past `secret-scan` runs.
- iOS beyond `Info.plist`; the Windows, Linux and web runners (not distributed).
