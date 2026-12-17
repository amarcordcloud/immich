# Changes Log

Amarcord server is a modified fork of [Immich](https://github.com/immich-app/immich), licensed under the AGPL v3 (see `NOTICE.md`). We value openness and open source. This document is a short index of every Amarcord modification on top of upstream Immich.

The fork lives on the `amarcord/custom` branch. The upstream base is **v3.4.3** (`3cda48cf1`), merged in `6bf37863b`. Everything below is the diff from that tag to `HEAD`. v3.4.3 only touched `metadata.repository`, `telemetry.repository`, one e2e spec and version bumps, so no item below changed.

## Changes Made

1. Branding
2. Source-code link, attribution and AGPL notice
3. Mobile app identity & store release (iOS and Android)
4. Mobile login: fixed server, no networking settings
5. OIDC session id (`oauthSid`) exposed to clients
6. Account deletion (mobile and web)
7. Moderation: report, block, contacts, admin removal endpoints
8. Admin API additions: per-user statistics and email filter
9. Administration UI removed or hidden
10. Server version and update info hidden
11. FUTO Backups removed
12. Passkeys re-pointed to the Amarcord domain
13. Storage & quota semantics (decimal units, 0 and -1)
14. Internal map tiles service
15. Web feature settings trimmed
16. Emails
17. CI/CD & Docker packaging
18. i18n

The numbers are local to this file.

### 1. Branding & white-labeling
- Name, logos, favicon, manifest and PWA icons replaced (`web/static/`, `design/`, `mobile/assets/`). Wordmark in `web/src/lib/components/shared-components/Logo.svelte`.
- Font Google Sans replaced by Figtree (web and mobile, OFL licence files included).
- Colours follow the brand guidelines: blue `#4181ED` for actions and links, yellow `#F3B73F` for small highlights (`web/src/app.css`, `mobile/lib/constants/colors.dart`, `mobile/lib/theme/`).
- Swagger title and description, default external domain (`SERVER_URL`, default `https://app.amarcord.cloud`), contact email and source URL live in `server/src/constants.ts`.
- Splash screen, app titles, Android store metadata, Help & Feedback modal and error pages rebranded.
- The Immich admin text was restored in some places (`570b00e3e`) because it is part of the admin-only pages.

### 2. Source-code link, attribution and AGPL notice
- `NOTICE.md` and a `README.md` banner: fork of Immich, not affiliated with Immich or FUTO.
- `SOURCE_CODE_URL = https://amarcord.cloud/opensource` is returned as `versionUrl` and shown in the web About modal.
- `web/src/lib/components/shared-components/UpstreamAttribution.svelte` credits upstream in the UI.
- **Merge note:** keep this in every release. It is what satisfies AGPL section 13 for users of the service.

### 3. Mobile app identity & store release
- Bundle id and package renamed from `app.immich` to `app.amarcord` (Kotlin sources under `mobile/android/.../app/alextran/immich/`, Pigeon definitions, Info.plist, entitlements, Xcode project, Fastlane `Appfile`/`Fastfile`, `Signing.xcconfig`).
- Deep link / OAuth callback `app.amarcord:///oauth-callback` (`MOBILE_REDIRECT`, and the rewrite in `auth.service.ts`).
- Apple app-site association served from `web/static/.well-known/apple-app-site-association` and wired in `server/src/app.common.ts`.
- iOS icon regenerated (opaque square, per the guidelines), dark logo fix, Android adaptive icon assets replaced.
- Env-based mobile builds (`mobile/mise.toml`, `build-mobile.yml`).
- The widget extensions (iOS and Android) follow the same rename.
- **Local, uncommitted at the time of writing:** `mobile/ios/Runner.xcodeproj/project.pbxproj`, `mobile/ios/Runner/Info.plist`, `login_form.dart`.

### 4. Mobile login: fixed server, no networking settings
- The server URL is a build constant, `kServerUrl` (`--dart-define=SERVER_URL`, default `https://app.amarcord.cloud`, in `mobile/lib/constants/constants.dart`). The login form no longer asks for it.
- The whole networking settings screen was deleted: `endpoint_input`, `external_network_preference`, `local_network_preference`, `networking_settings`.
- `auth.service.dart` and `api.service.dart` simplified accordingly; `auth.service_test.dart` cut down to match.
- **Merge note:** upstream touches these files often. Re-apply by intent, not by patch.

### 5. OIDC session id (`oauthSid`) exposed to clients
- `session.oauthSid` is returned from `getMyAuth` and from `logout` (`AuthDto`, `LogoutResponseDto`, `auth.service.ts`, `session.repository.ts` and its SQL).
- Lets the client end the identity-provider session on sign-out. The SDK (`packages/sdk/src/fetch-client.ts`) and the mobile login form use it.
- Tests in `auth.service.spec.ts`.

### 6. Account deletion
- Deletion is done on the Amarcord account portal (`ACCOUNT_URL`, default `https://account.amarcord.cloud`), not through an Immich server endpoint. The server in this repo has no new delete route.
- Mobile: `delete_account_tile.dart` in settings opens the portal in an in-app browser (`kAccountUrl`, Android manifest entry). The app signs out after deletion (`4bb20421f`).
- Web: a "Danger zone / Delete account" entry in `UserProfileSettings.svelte`.
- Needed for App Store and Play Store policy.

### 7. Moderation: report, block, contacts
Needed for App Store review (user-generated content).
- **Server:**
  - `GET` album-asset lookup on `AlbumController`, so a client can tell who owns an asset in a shared album.
  - New `AlbumAdminController`: remove assets from any album; remove a user from every album owned by another user.
  - New `SharedLinkAdminController`: read and revoke any shared link.
  - Repository support in `album`, `album-user` and `shared-link` repositories, with unit tests.
- **Mobile:** `moderation.service.dart`, `report_asset_sheet.dart`, `report_user_sheet.dart`, `contacts.page.dart`, menu entry in the app bar dialog, back navigation after a report.
- **Web:** `moderation.service.ts`, Report/ReportAsset/ReportUser/ReportSent modals, `/contacts` page, report action in the asset viewer nav bar.
- **Not in this repo:** how a report reaches the team, and who calls the admin endpoints (the moderation back office). Check `../monolith` and `../app` before documenting it.

### 8. Admin API additions
- `GET /server/statistics/user?userId=` (`Permission.ServerStatistics`, admin): usage and quota for a single user. `getUserStats(userId?)` filter added to the repository.
- `searchUsersAdmin` accepts an `email` filter (`user.repository.ts`).
- Both are used by external tooling, not by the UI.

### 9. Administration UI removed or hidden
- The server configuration page is removed from web (`admin/system-settings`, `AdminPageLayout`, `commands.ts`).
- Mobile "Administration" button was added and then removed again (`5bf292b9b`, `64aa8b52a`).
- Web account panel: the Immich admin page link is relabelled "Immich admin" (`immich_admin`), and a new "Administration" button opens the account portal (`PUBLIC_ACCOUNT_URL`, `AccountInfoPanel.svelte`).
- Admin backups pages deleted with FUTO backups (item 11).
- Maintenance page simplified (`web/src/routes/maintenance/`).
- The onboarding steps for backup and server privacy are removed.
- The admin API routes themselves are **not** blocked in this fork. Only the UI is.

### 10. Server version and update info hidden
- `server_update_notification`, the version row of the app bar dialog, the advanced-settings version row, and the web `ServerStatus` version history are gone or static.
- `versionUrl` points at the source-code page, not at GitHub releases.

### 11. FUTO Backups removed
- Deleted: `futo-backups.service.ts`, `futo.layout.tsx`, `license.email.tsx`, the `getBackupsStatePath` helper, the `Rollback` maintenance action, the Yucca hooks in `maintenance-worker.service.ts`, admin backups pages and reminder, and the two e2e specs.
- `package.json` dependencies and `pnpm-lock.yaml` updated.
- `ServerFeatures.backups` is now always `false` and kept only because clients require the field.
- **Merge note:** upstream keeps extending this code (v3.4.x did). Expect conflicts in `maintenance-worker.service.ts` and `maintenance.dto.ts`; resolve by deleting.

### 12. Passkeys re-pointed to the Amarcord domain
- Passkeys stay **enabled** (unlike a blocked-route approach). Only the identity changes: `RP_NAME = 'Amarcord'`, `MOBILE_RP_ID` derived from `SERVER_URL`.
- Android asset links and the iOS associated domain must be served from that host.
- `passkey.service.spec.ts` updated.

### 13. Storage & quota semantics
- Byte units are decimal (kB, MB, GB, base 1000) on server, web and mobile: `server/src/utils/bytes.ts`, `web/src/lib/utils/byte-units.ts`, `mobile/lib/utils/bytes_units.dart`. Default download archive size is 4 GB.
- Quota `0` means no space and `-1` means unlimited. Server: `auth.service.ts` and `user-admin.service.ts` now test `typeof quotaSizeInBytes === 'number'`, so a quota of `0` is saved and synced instead of ignored. Mobile: default quota `-1`, `hasQuota` is `>= 0`, and a `0` quota shows as full. Web: the storage bar shows full at `0`.
- Tests updated, including `byte-units.spec.ts` and `server.service.spec.ts`.

### 14. Internal map tiles service
- Default map styles point at `https://tiles.amarcord.cloud/v1/styles/{light,dark}.json`, with the host added to the CSP (`helmet.json`).
- Mobile `openapi_patching.dart` and `server_info.provider.dart`, docs and tests follow.
- **Merge note:** upstream's path is `/v1/style/`, ours is `/v1/styles/`. Do not take upstream's value.

### 15. Web feature settings trimmed
- People settings removed from `FeatureSettings.svelte`; user settings list, sharing settings and profile settings reduced (`215c590ed`).
- Utilities menu loses the app download and Obtainium entries.
- The `/buy` page redirects to the photos page (product keys are an Immich/FUTO purchase).
- The `/link` route loses the `backups` and `activate_license` targets.

### 16. Emails
- Email layout and footer rebranded; support address from `SUPPORT_EMAIL`.
- License email deleted with FUTO.

### 17. CI/CD & Docker packaging
- `docker.yml` and `test.yml` also run on `amarcord/custom`.
- Docker build matrix cut down: no OpenVINO, ArmNN, RKNN or ROCm machine-learning images; single `linux/amd64,linux/arm64` platform set.
- `build-mobile.yml` and Fastlane use the new ids.
- `server/Dockerfile` and `Dockerfile.dev` adjusted.

### 18. i18n
- New keys for account deletion (3 keys, translated in every locale file) and for contacts and report/block (`en.json` and `it.json`, 18 keys).
- Other locale diffs rename "Immich" to "Amarcord" in strings and drop the FUTO backup keys.
- Not checked: whether all locales carry real translations for the contacts and report keys.

# Updating fork

1. Add the Immich repository as `upstream` (once) and fetch its tags.
   `git remote add upstream git@github.com:immich-app/immich.git`
   `git fetch upstream --tags`
2. Create a branch from `amarcord/custom` and merge the new tag.
   `git merge vX.Y.Z`
3. Resolve the conflicts in three groups.
   - Files the fork never touched (`git diff --name-only <previous upstream tag> amarcord/custom` does not list them): take upstream's version as is, `git checkout vX.Y.Z -- <path>`. Upstream releases patch versions from a release branch with cherry-picks, so many conflicts are upstream against its own backports.
   - Lock files and generated files (`pnpm-lock.yaml`, `open-api/`, `mobile/openapi/`, `i18n/`): take upstream's and regenerate (`pnpm install`, `mise run //:open-api`). Re-add our i18n keys afterwards (item 18).
   - Fork-touched files: re-merge with the previous upstream tag as the base (`git merge-file`), then resolve what is left by intent, using this file.
4. Check both ways:
   - `git diff --name-only vX.Y.Z HEAD` lists only fork files, or new ones you can explain.
   - Every file in `git diff --name-only <previous upstream tag> amarcord/custom` still differs from upstream, or you can explain why not.
   - Nothing reintroduces `app.immich`, `tiles.immich.cloud`, `my.immich.app`, FUTO or Yucca (`git grep -iE 'app\.immich|tiles\.immich|my\.immich|futo|yucca' -- ':!i18n' ':!docs'`).
   - New upstream UI that shows the server version, the admin config, or backups has been hidden as in items 9 to 11.
5. Run the server unit and medium tests, the web unit tests, the mobile tests and the e2e suite. Specs we edited (`auth`, `album`, `shared-link`, `server`, `passkey`, `version`, `system-config`) are the most likely to go red on a merge.
6. Update this file.
