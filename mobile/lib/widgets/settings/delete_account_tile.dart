import 'dart:async';
import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:immich_mobile/constants/constants.dart';
import 'package:immich_mobile/extensions/build_context_extensions.dart';
import 'package:immich_mobile/generated/translations.g.dart';
import 'package:immich_mobile/providers/api.provider.dart';
import 'package:immich_mobile/providers/auth.provider.dart';
import 'package:immich_mobile/providers/websocket.provider.dart';
import 'package:immich_mobile/routing/router.dart';
import 'package:immich_mobile/services/api.service.dart';
import 'package:immich_ui/immich_ui.dart';
import 'package:logging/logging.dart';
import 'package:openapi/api.dart';

final _log = Logger('DeleteAccountTile');

/// Opens the account portal's deletion page in an in-app browser (same mechanism as the OIDC login: the URL can't be
/// changed or opened in another browser). When the browser is closed, the session is checked against the server and,
/// if it no longer exists (account deleted), the user is logged out like on a normal logout.
class DeleteAccountTile extends ConsumerWidget {
  const DeleteAccountTile({super.key, this.compact = false});

  /// A plain list tile (tablet side list) instead of a settings card (phone list).
  final bool compact;

  Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    final router = context.router;
    final api = ref.read(apiServiceProvider);
    final auth = ref.read(authProvider.notifier);
    final websocket = ref.read(websocketProvider.notifier);

    var accountDeleted = false;
    try {
      // The page is expected to either redirect to `app.amarcord:///close` or `app.amarcord:///account-deleted` or the user dismisses the browser;
      // both end here, and what matters is the state of the session afterwards.
      final callback = await FlutterWebAuth2.authenticate(
        url: Uri.parse('$kAccountUrl/delete').replace(queryParameters: {'mobile': Platform.operatingSystem}).toString(),
        callbackUrlScheme: 'app.amarcord',
      );
      accountDeleted = Uri.tryParse(callback)?.path == '/account-deleted';
    } on PlatformException catch (error) {
      if (error.code != 'CANCELED') {
        _log.warning('Account deletion browser failed: $error');
      }
    } catch (error) {
      _log.warning('Account deletion browser failed: $error');
    }

    // `account-deleted` forces the sign out; otherwise it depends on the session state on the server.
    if (accountDeleted || await _sessionExpired(api)) {
      await auth.logout();
      websocket.disconnect();
      unawaited(router.replaceAll([const LoginRoute()]));
    }
  }

  /// True only when the server says the session is gone; network errors keep the user signed in.
  Future<bool> _sessionExpired(ApiService api) async {
    try {
      final res = await api.authenticationApi.validateAccessToken();
      return res == null || res.authStatus != true;
    } on ApiException catch (e) {
      return e.code == HttpStatus.unauthorized || e.code == HttpStatus.forbidden;
    } catch (error) {
      _log.warning('Unable to validate the session: $error');
      return false;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = context.colorScheme.error;

    if (compact) {
      return ListTile(
        title: Text(context.t.delete_account, style: TextStyle(color: color)),
        leading: Icon(Icons.delete_outline, color: color),
        onTap: () => _deleteAccount(context, ref),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(32, 24, 32, 4),
          child: Text(
            context.t.danger_zone.toUpperCase(),
            style: context.textTheme.labelLarge?.copyWith(color: color, letterSpacing: 1, fontWeight: FontWeight.w600),
          ),
        ),
        SettingsCard(
          icon: Icons.delete_outline,
          title: context.t.delete_account,
          subtitle: context.t.delete_account_subtitle,
          color: color,
          onTap: () => _deleteAccount(context, ref),
        ),
      ],
    );
  }
}
