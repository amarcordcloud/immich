import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:immich_mobile/domain/models/user.model.dart';
import 'package:immich_mobile/extensions/build_context_extensions.dart';
import 'package:immich_mobile/extensions/theme_extensions.dart';
import 'package:immich_mobile/generated/translations.g.dart';
import 'package:immich_mobile/presentation/pages/user_selection.page.dart';
import 'package:immich_mobile/presentation/widgets/contacts/report_user_sheet.dart';
import 'package:immich_mobile/services/moderation.service.dart';
import 'package:immich_mobile/widgets/common/immich_toast.dart';
import 'package:immich_mobile/widgets/common/user_circle_avatar.dart';

@RoutePage()
class ContactsPage extends HookConsumerWidget {
  const ContactsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactsAsync = ref.watch(usersProvider);
    // Blocked in this session: hidden right away, the next sync drops them for good.
    final blockedIds = useState<Set<String>>({});

    void showError() {
      ImmichToast.show(
        context: context,
        msg: context.t.contacts_action_error,
        toastType: ToastType.error,
        gravity: ToastGravity.BOTTOM,
      );
    }

    Future<void> block(UserDto user) async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
          title: Text(context.t.block_user_title(name: user.name)),
          content: Text(context.t.block_user_content(name: user.name)),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(context.t.cancel)),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: context.colorScheme.error,
                foregroundColor: context.colorScheme.onError,
                shape: const StadiumBorder(),
              ),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(context.t.block),
            ),
          ],
        ),
      );

      if (confirmed != true) {
        return;
      }

      try {
        await ref.read(moderationServiceProvider).blockUser(user.id);
        blockedIds.value = {...blockedIds.value, user.id};
        if (!context.mounted) {
          return;
        }
        ImmichToast.show(
          context: context,
          msg: context.t.user_blocked(name: user.name),
          toastType: ToastType.success,
        );
      } catch (_) {
        if (context.mounted) {
          showError();
        }
      }
    }

    Future<void> report(UserDto user) async {
      final sent = await showReportUserSheet(context, ref, user);
      if (sent == true && context.mounted) {
        ImmichToast.show(context: context, msg: context.t.report_sent, toastType: ToastType.success);
      }
    }

    void showUserActions(UserDto user) {
      unawaited(
        showModalBottomSheet(
          backgroundColor: context.colorScheme.surfaceContainer,
          isScrollControlled: false,
          context: context,
          builder: (sheetContext) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: 24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.flag_outlined),
                    title: Text(context.t.report),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      unawaited(report(user));
                    },
                  ),
                  ListTile(
                    leading: Icon(Icons.block_rounded, color: context.colorScheme.error),
                    title: Text(context.t.block, style: TextStyle(color: context.colorScheme.error)),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      unawaited(block(user));
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    Widget buildList(List<UserDto> all) {
      final contacts = all.where((u) => !blockedIds.value.contains(u.id)).toList()
        ..sort((a, b) {
          final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
          return byName != 0 ? byName : a.email.toLowerCase().compareTo(b.email.toLowerCase());
        });

      if (contacts.isEmpty) {
        return Center(
          child: Text(
            context.t.contacts_empty,
            style: context.textTheme.bodyMedium?.copyWith(color: context.colorScheme.onSurfaceSecondary),
          ),
        );
      }

      return ListView.builder(
        itemCount: contacts.length,
        itemBuilder: (context, index) {
          final user = contacts[index];
          return ListTile(
            leading: UserCircleAvatar(user: user),
            title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.w500)),
            subtitle: Text(user.email, style: TextStyle(color: context.colorScheme.onSurfaceSecondary)),
            trailing: IconButton(
              icon: const Icon(Icons.more_horiz_rounded),
              onPressed: () => showUserActions(user),
            ),
            onTap: () => showUserActions(user),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.maybePop(),
        ),
        centerTitle: true,
        title: Text(context.t.contacts),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(context.t.contacts_subtitle, style: context.textTheme.bodySmall),
          ),
          Expanded(
            child: contactsAsync.when(
              data: buildList,
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => Center(child: Text(context.t.contacts_action_error)),
            ),
          ),
        ],
      ),
    );
  }
}
