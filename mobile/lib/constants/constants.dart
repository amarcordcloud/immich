import 'dart:io';

const String kMobileMetadataKey = "mobile-app";

// Hardcoded server URL used by the login flow (the server selection step is removed).
// Can be overridden at build time with: --dart-define=SERVER_URL=https://your.server
const String kServerUrl = String.fromEnvironment('SERVER_URL', defaultValue: 'https://app.amarcord.cloud');

// Amarcord account portal (account deletion happens there, in an in-app browser).
// Can be overridden at build time with: --dart-define=ACCOUNT_URL=https://account.your.server
const String kAccountUrl = String.fromEnvironment('ACCOUNT_URL', defaultValue: 'https://account.amarcord.cloud');

// Number of log entries to retain on app start
const int kLogTruncateLimit = 2000;

// Sync
const int kSyncEventBatchSize = 5000;

// Hash batch limits
final int kBatchHashFileLimit = Platform.isIOS ? 32 : 512;

// Secure storage keys
const String kSecuredPinCode = "secured_pin_code";

// background_downloader task groups
const String kManualUploadGroup = 'manual_upload_group';
const String kBackupGroup = 'backup_group';
const String kBackupLivePhotoGroup = 'backup_live_photo_group';
const String kDownloadGroupImage = 'group_image';
const String kDownloadGroupVideo = 'group_video';
const String kDownloadGroupLivePhoto = 'group_livephoto';
const String kShareDownloadGroup = 'group_share';

// Timeline constants
const int kTimelineAssetLoadBatchSize = 1024;
const int kTimelineAssetLoadOppositeSize = 64;

// Widget keys
const String kWidgetAuthToken = "widget_auth_token";
const String kWidgetServerEndpoint = "widget_server_url";
const String kWidgetCustomHeaders = "widget_custom_headers";

// add widget identifiers here for new widgets
// these are used to force a widget refresh
// (iOSName, androidFQDN)
const List<(String, String)> kWidgetNames = [
  ('cloud.amarcord.app.widget.random', 'cloud.amarcord.app.widget.RandomReceiver'),
  ('cloud.amarcord.app.widget.memory', 'cloud.amarcord.app.widget.MemoryReceiver'),
];

const int kMinMonthsToEnableScrubberSnap = 12;

const String kSupportEmail = 'hello@amarcord.cloud';

// AGPL v3 section 13: users of the app must be offered the source code of this modified version
const String kSourceCodeUrl = 'https://amarcord.cloud/opensource';
const String kUpstreamAttribution =
    'Amarcord is based on Immich (https://immich.app), open-source software licensed under the GNU AGPL v3. '
    'Source code: $kSourceCodeUrl';

const int kPhotoTabIndex = 0;
const int kSearchTabIndex = 1;
const int kAlbumTabIndex = 2;
// ignore: unused-code
const int kLibraryTabIndex = 3;

// Workaround for SQLite's variable limit (SQLITE_MAX_VARIABLE_NUMBER = 32766)
const int kDriftMaxChunk = 32000;
