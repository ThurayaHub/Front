import 'package:flutter/material.dart';
import 'package:thuraya/core/auth/authentication_guard.dart';
import 'package:thuraya/core/network/api_client.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/features/account/presentation/widgets/profile_contact_sheet.dart';
import 'package:thuraya/features/account/presentation/widgets/profile_page_support.dart';
import 'package:thuraya/features/restaurant_reviews/services/moderation_service.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

Map<String, String> reportReasons(AppLocalizations l) => {
  'indecency': l.modIndecency,
  'threat': l.modThreat,
  'privacy': l.modPrivacy,
  'fake': l.modFake,
  'spam': l.modSpam,
  'irrelevant': l.modIrrelevant,
  'other': l.modOther,
};

class ModerationMenu extends StatefulWidget {
  const ModerationMenu({super.key, required this.reviewId, this.photoId});
  final int reviewId;
  final int? photoId;

  @override
  State<ModerationMenu> createState() => _ModerationMenuState();
}

class _ModerationMenuState extends State<ModerationMenu> {
  bool _busy = false;

  Future<void> _select(String action) async {
    if (_busy) return;
    final review = widget.reviewId;
    final photo = widget.photoId;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final viewer = ModalRoute.of(context);
    final client = ModerationService();
    setState(() => _busy = true);
    String? feedback;
    bool closeViewer = false;
    try {
      feedback = await AuthenticationGuard.requireAuthentication<String>(
        context,
        () async {
          if (action == 'block') {
            final accepted = await showProfileConfirmation(
              context,
              title: l.modBlock,
              message: l.modBlockHelp,
              actionLabel: l.modBlock,
            );
            if (!accepted) return '';
            await client.block(review);
            closeViewer = true;
            return l.modBlockedDone;
          }
          final reason = await showProfileSheet<String>(
            context,
            (sheet) => ProfileSheetLayout(
              title: l.modReason,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final item in reportReasons(l).entries)
                    ListTile(
                      title: Text(item.value),
                      onTap: () => Navigator.pop(sheet, item.key),
                    ),
                ],
              ),
            ),
          );
          if (reason == null) return '';
          final hidden = await client.report(
            review,
            reason,
            photoId: photo,
            author: action == 'author',
          );
          closeViewer = hidden;
          return hidden ? l.modHidden : l.modThanks;
        },
      );
      if (photo != null &&
          viewer?.isCurrent == true &&
          mounted &&
          closeViewer) {
        Navigator.pop(context);
      }
    } on ApiException catch (e) {
      feedback = switch (e.statusCode) {
        409 => l.modAlready,
        403 => l.modOwn,
        _ => l.modFailed,
      };
    } catch (_) {
      feedback = l.modFailed;
    } finally {
      client.close();
      if (mounted) setState(() => _busy = false);
    }
    if (messenger.mounted && feedback != null && feedback.isNotEmpty) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(feedback)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PopupMenuButton<String>(
      tooltip: l.modMenu,
      enabled: !_busy,
      onSelected: _select,
      icon: Icon(
        Icons.more_vert_rounded,
        color: widget.photoId == null
            ? context.colors.textSecondary
            : Colors.white,
      ),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'report',
          child: Text(widget.photoId == null ? l.modReview : l.modPhoto),
        ),
        if (widget.photoId == null)
          PopupMenuItem(value: 'author', child: Text(l.modAuthor)),
        PopupMenuItem(value: 'block', child: Text(l.modBlock)),
      ],
    );
  }
}
