import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:immich_mobile/extensions/build_context_extensions.dart';
import 'package:immich_mobile/extensions/theme_extensions.dart';
import 'package:immich_mobile/generated/translations.g.dart';
import 'package:immich_mobile/services/moderation.service.dart';

class _ReportAssetSheet extends HookConsumerWidget {
  const _ReportAssetSheet({required this.assetId, this.albumId, this.sharedLinkId});

  final String assetId;
  final String? albumId;
  final String? sharedLinkId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reason = useState<AssetReportReason?>(null);
    final text = useTextEditingController();
    final isSending = useState(false);
    final failed = useState(false);
    // Rebuild while typing: the text is mandatory for "Something else".
    useListenable(text);

    final labels = {
      AssetReportReason.sexualContentInvolvingMinor: context.t.report_asset_reason_minor,
      AssetReportReason.intimateImageWithoutConsent: context.t.report_asset_reason_intimate,
      AssetReportReason.violenceHateOrTerrorism: context.t.report_asset_reason_violence,
      AssetReportReason.showsMeWithoutConsent: context.t.report_asset_reason_shows_me,
      AssetReportReason.copyrightOrOtherRights: context.t.report_asset_reason_copyright,
      AssetReportReason.other: context.t.report_reason_other,
    };

    final canSend =
        !isSending.value &&
        reason.value != null &&
        (reason.value != AssetReportReason.other || text.text.trim().isNotEmpty);

    Future<void> send() async {
      isSending.value = true;
      failed.value = false;
      try {
        await ref
            .read(moderationServiceProvider)
            .reportAsset(
              assetId,
              reason.value!,
              albumId: albumId,
              sharedLinkId: sharedLinkId,
              reasonText: reason.value == AssetReportReason.other ? text.text : null,
            );
        if (context.mounted) {
          Navigator.of(context).pop(true);
        }
      } catch (_) {
        failed.value = true;
        isSending.value = false;
      }
    }

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 24, 20, 16 + MediaQuery.of(context).viewInsets.bottom),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.t.report_asset_title, style: context.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                context.t.report_asset_subtitle,
                style: context.textTheme.bodyMedium?.copyWith(color: context.colorScheme.onSurfaceSecondary),
              ),
              const SizedBox(height: 8),
              RadioGroup<AssetReportReason>(
                groupValue: reason.value,
                onChanged: (value) => reason.value = value,
                child: Column(
                  children: [
                    for (final entry in labels.entries)
                      RadioListTile<AssetReportReason>(
                        contentPadding: EdgeInsets.zero,
                        value: entry.key,
                        title: Text(entry.value),
                      ),
                  ],
                ),
              ),
              if (reason.value == AssetReportReason.other)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TextField(
                    controller: text,
                    maxLines: 4,
                    minLines: 2,
                    maxLength: 1000,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      hintText: context.t.report_reason_other_hint,
                    ),
                  ),
                ),
              if (failed.value)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    context.t.contacts_action_error,
                    style: TextStyle(color: context.colorScheme.error),
                  ),
                ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(shape: const StadiumBorder(), padding: const EdgeInsets.all(14)),
                  onPressed: canSend ? send : null,
                  child: isSending.value
                      ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(context.t.send_report),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  style: TextButton.styleFrom(shape: const StadiumBorder(), padding: const EdgeInsets.all(14)),
                  onPressed: isSending.value ? null : () => Navigator.of(context).pop(false),
                  child: Text(context.t.back),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens the bottom sheet to report an asset seen through an album, then confirms with a dialog and goes back to the album.
Future<void> reportAsset(BuildContext context, String assetId, String albumId) async {
  final router = context.router;
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.colorScheme.surfaceContainer,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) => _ReportAssetSheet(assetId: assetId, albumId: albumId),
  );
  if (sent == true && context.mounted) {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.t.report_asset_sent_title),
        content: Text(context.t.report_asset_sent_message),
        actions: [TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(context.t.ok))],
      ),
    );
    // The photo is gone from the album: leave the viewer and go back to it.
    await router.maybePop();
  }
}
