import 'dart:convert';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:immich_mobile/domain/models/store.model.dart';
import 'package:immich_mobile/entities/store.entity.dart';
import 'package:immich_mobile/infrastructure/repositories/network.repository.dart';

/// Reasons accepted by the proxy for a user report (`ReportReason` enum, sent as string).
enum UserReportReason {
  spam('Spam'),
  inappropriateContent('InappropriateContent'),
  harassmentOrThreat('HarassmentOrThreat'),
  other('Other');

  const UserReportReason(this.value);
  final String value;
}

/// Reasons accepted by the proxy for an asset report.
enum AssetReportReason {
  sexualContentInvolvingMinor('SexualContentInvolvingMinor'),
  intimateImageWithoutConsent('IntimateImageWithoutConsent'),
  violenceHateOrTerrorism('ViolenceHateOrTerrorism'),
  showsMeWithoutConsent('ShowsMeWithoutConsent'),
  copyrightOrOtherRights('CopyrightOrOtherRights'),
  other('Other');

  const AssetReportReason(this.value);
  final String value;
}

class ModerationException implements Exception {
  const ModerationException(this.statusCode, this.message);
  final int statusCode;
  final String message;

  @override
  String toString() => 'ModerationException($statusCode): $message';
}

/// Amarcord specific endpoints, served by the proxy under `/__amarcord` (not part of the Immich API).
/// The answer is 202: the request is processed asynchronously.
class ModerationService {
  static const _prefix = '/__amarcord';

  Uri _uri(String path) {
    final endpoint = Store.tryGet(StoreKey.serverEndpoint) ?? '';
    final base = Uri.parse(endpoint);
    // The endpoint ends with `/api`; our routes live at the root of the same host.
    return base.replace(path: '$_prefix$path', query: '');
  }

  Future<void> _post(String path, Map<String, Object?> body) async {
    final res = await NetworkRepository.client.post(
      _uri(path),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      var message = res.reasonPhrase ?? 'Request failed';
      try {
        final data = jsonDecode(res.body);
        if (data is Map && data['message'] is String) {
          message = data['message'] as String;
        }
      } catch (_) {}
      throw ModerationException(res.statusCode, message);
    }
  }

  Future<void> blockUser(String userId) => _post('/blocks', {'userId': userId});

  Future<void> reportUser(String userId, UserReportReason reason, {String? reasonText}) => _post('/reports/users', {
    'userId': userId,
    'reason': reason.value,
    if (reasonText != null && reasonText.trim().isNotEmpty) 'reasonText': reasonText.trim(),
  });

  /// Reports an asset seen through an album (`albumId`) or a shared link (`sharedLinkId`): exactly one of the two.
  Future<void> reportAsset(
    String assetId,
    AssetReportReason reason, {
    String? albumId,
    String? sharedLinkId,
    String? reasonText,
  }) {
    assert((albumId == null) != (sharedLinkId == null), 'Provide either albumId or sharedLinkId');
    return _post('/reports/assets', {
      'assetId': assetId,
      if (albumId != null) 'albumId': albumId,
      if (sharedLinkId != null) 'sharedLinkId': sharedLinkId,
      'reason': reason.value,
      if (reasonText != null && reasonText.trim().isNotEmpty) 'reasonText': reasonText.trim(),
    });
  }
}

final moderationServiceProvider = Provider((ref) => ModerationService());
