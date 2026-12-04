import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:immich_mobile/extensions/build_context_extensions.dart';
import 'package:immich_mobile/models/server_info/server_info.model.dart';
import 'package:immich_mobile/providers/server_info.provider.dart';

class ServerUpdateNotification extends HookConsumerWidget {
  const ServerUpdateNotification({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final serverInfoState = ref.watch(serverInfoProvider);

    const Color errorColor = Color.fromARGB(85, 253, 97, 83);
    final Color infoColor = context.isDarkTheme
        ? context.primaryColor.withAlpha(55)
        : context.primaryColor.withAlpha(25);
    return SizedBox(
      width: double.infinity,
      child: Container(
        decoration: BoxDecoration(
          color: serverInfoState.versionStatus == VersionStatus.error ? errorColor : infoColor,
          borderRadius: const BorderRadius.all(Radius.circular(8)),
          border: Border.all(
            color: serverInfoState.versionStatus == VersionStatus.error
                ? errorColor
                : context.primaryColor.withAlpha(50),
            width: 0.75,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                serverInfoState.versionStatus.message,
                textAlign: TextAlign.start,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.labelLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
