import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:immich_mobile/domain/models/user.model.dart';
import 'package:immich_mobile/extensions/build_context_extensions.dart';
import 'package:immich_mobile/extensions/theme_extensions.dart';
import 'package:immich_mobile/generated/translations.g.dart';
import 'package:immich_mobile/services/moderation.service.dart';

/// Bottom sheet to report a person. Resolves to true when the report was sent.
Future<bool?> showReportUserSheet(BuildContext context, WidgetRef ref, UserDto user) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.colorScheme.surfaceContainer,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) => _ReportUserSheet(user: user),
  );
}

class _ReportUserSheet extends HookConsumerWidget {
  const _ReportUserSheet({required this.user});

  final UserDto user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reason = useState<UserReportReason?>(null);
    final text = useTextEditingController();
    final isSending = useState(false);
    final failed = useState(false);
    // Rebuild while typing: the text is mandatory for "Something else".
    useListenable(text);

    final labels = {
      UserReportReason.spam: context.t.report_reason_spam,
      UserReportReason.inappropriateContent: context.t.report_reason_inappropriate_content,
      UserReportReason.harassmentOrThreat: context.t.report_reason_harassment_or_threats,
      UserReportReason.other: context.t.report_reason_other,
    };

    final canSend =
        !isSending.value &&
        reason.value != null &&
        (reason.value != UserReportReason.other || text.text.trim().isNotEmpty);

    Future<void> send() async {
      isSending.value = true;
      failed.value = false;
      try {
        await ref
            .read(moderationServiceProvider)
            .reportUser(
              user.id,
              reason.value!,
              reasonText: reason.value == UserReportReason.other ? text.text : null,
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
              Text(context.t.report_user_title, style: context.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                context.t.report_user_subtitle,
                style: context.textTheme.bodyMedium?.copyWith(color: context.colorScheme.onSurfaceSecondary),
              ),
              const SizedBox(height: 8),
              RadioGroup<UserReportReason>(
                groupValue: reason.value,
                onChanged: (value) => reason.value = value,
                child: Column(
                  children: [
                    for (final entry in labels.entries)
                      RadioListTile<UserReportReason>(
                        contentPadding: EdgeInsets.zero,
                        value: entry.key,
                        title: Text(entry.value),
                      ),
                  ],
                ),
              ),
              if (reason.value == UserReportReason.other)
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
