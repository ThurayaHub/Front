import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:thuraya/core/auth/auth_scope.dart';
import 'package:thuraya/features/account/presentation/widgets/profile_page_support.dart';
import 'package:thuraya/features/restaurant_reviews/presentation/moderation_menu.dart';
import 'package:thuraya/features/restaurant_reviews/services/moderation_service.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

class ModerationPage extends StatefulWidget {
  const ModerationPage({super.key, this.admin = false});
  final bool admin;

  @override
  State<ModerationPage> createState() => _ModerationPageState();
}

class _ModerationPageState extends State<ModerationPage> {
  final _service = ModerationService();
  late final int? _viewer;
  bool _busy = true;
  bool _failed = false;
  List<dynamic> _accounts = [];
  List<dynamic> _reviews = [];

  bool get _allowed {
    final user = AuthScope.read(context).user;
    return user != null &&
        user.id == _viewer &&
        (!widget.admin || (kIsWeb && user.role == 'Admin'));
  }

  @override
  void initState() {
    super.initState();
    _viewer = AuthScope.read(context).user?.id;
    _load();
  }

  @override
  void dispose() {
    _service.close();
    super.dispose();
  }

  Future<void> _load([Future<void> Function()? change]) async {
    if (!_allowed) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      if (change != null) await change();
      if (!mounted || !_allowed) return;
      if (widget.admin) {
        final queue = await _service.queue();
        _accounts = queue['banned'] as List;
        _reviews = queue['reviews'] as List;
      } else {
        _accounts = await _service.blocks();
      }
    } catch (_) {
      _failed = true;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirm(
    String title,
    String message,
    Future<void> Function() change,
  ) async {
    if (await showProfileConfirmation(
          context,
          title: title,
          message: message,
          actionLabel: title,
        ) &&
        mounted) {
      await _load(change);
    }
  }

  void _preview(int id) {
    final bytes = _service.preview(id);
    showDialog<void>(
      context: context,
      builder: (dialog) {
        final user = AuthScope.watch(dialog).user;
        if (user?.id != _viewer || user?.role != 'Admin') {
          return const SizedBox.shrink();
        }
        return AlertDialog(
          content: SizedBox(
            width: 580,
            height: 420,
            child: FutureBuilder<Uint8List>(
              future: bytes,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(AppLocalizations.of(context).modFailed),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                return InteractiveViewer(
                  child: Image.memory(
                    snapshot.requireData,
                    fit: BoxFit.contain,
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: Text(MaterialLocalizations.of(dialog).closeButtonLabel),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    AuthScope.watch(context);
    final allowed = _allowed;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.admin ? l.modQueue : l.modBlocked),
        actions: [
          IconButton(
            tooltip: l.refresh,
            onPressed: allowed && !_busy ? () => _load() : null,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: !allowed || _failed
                ? Text(l.modFailed)
                : _busy
                ? const CircularProgressIndicator()
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (widget.admin && _accounts.isNotEmpty)
                        ExpansionTile(
                          title: Text(l.modBannedUsers),
                          children: _accounts.map(_account).toList(),
                        ),
                      if (!widget.admin) ..._accounts.map(_account),
                      if (widget.admin)
                        for (final review in _reviews) _review(review),
                      if (widget.admin ? _reviews.isEmpty : _accounts.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Center(
                            child: Text(
                              widget.admin ? l.modEmpty : l.modEmptyBlocks,
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _account(dynamic account) {
    final l = AppLocalizations.of(context);
    final int id = account['id'];
    return ListTile(
      title: Text(account['name']),
      trailing: TextButton(
        onPressed: () => _load(
          () => widget.admin ? _service.ban(id, false) : _service.unblock(id),
        ),
        child: Text(widget.admin ? l.modRestoreUser : l.modUnblock),
      ),
    );
  }

  Widget _review(Map<String, dynamic> review) {
    final l = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              [
                review['restaurant'],
                review['branch'],
              ].whereType<String>().join(' · '),
              style: style.titleMedium,
            ),
            Text([review['author'], "${review['stars']} ★"].join(' · ')),
            if (review['comment'] != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: SelectableText(review['comment']),
              ),
            _actions(review),
            for (final photo in review['photos']) ...[
              const Divider(),
              OutlinedButton.icon(
                onPressed: () => _preview(photo['id']),
                icon: const Icon(Icons.image_outlined),
                label: Text(l.modPreview),
              ),
              _actions(review, photo: photo),
            ],
            if (review['userId'] != _viewer && review['isActive'] == true) ...[
              const Divider(),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  onPressed: () => _confirm(
                    l.modBan,
                    l.modBanHelp,
                    () => _service.ban(review['userId'], true),
                  ),
                  icon: const Icon(Icons.person_off_outlined),
                  label: Text(l.modBan),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _actions(Map<String, dynamic> review, {Map<String, dynamic>? photo}) {
    final l = AppLocalizations.of(context);
    final labels = reportReasons(l);
    final id = photo?['id'] as int?;
    final reports = (review['reports'] as List).where(
      (p) => p['photoId'] == id,
    );
    final hold = (photo ?? review)['holdReason'];
    final requiresApproval =
        reports.isEmpty || (hold != null && hold != 'reported');
    final status = switch (hold) {
      'ai' => l.modAiFlag,
      'keyword' => l.modKeyword,
      'unavailable' => l.modUnavailable,
      'reported' => l.modReported,
      null => l.modApproved,
      _ => l.modPending,
    };
    Future<void> decide(String action) => _service.decide(review, id, action);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(status, style: Theme.of(context).textTheme.titleSmall),
        ),
        for (final report in reports)
          Text(
            (report['reportAuthor'] == true
                    ? '${l.modReportOnAuthor} · '
                    : '') +
                (labels[report['reason']] ?? l.modOther),
          ),
        if (review['userId'] != _viewer)
          Wrap(
            spacing: 8,
            children: [
              if (hold != null || reports.isNotEmpty)
                FilledButton.tonal(
                  onPressed: () => _load(
                    () => decide(requiresApproval ? 'approve' : 'dismiss'),
                  ),
                  child: Text(requiresApproval ? l.modApprove : l.modDismiss),
                ),
              TextButton(
                onPressed: () => _confirm(
                  l.modRemove,
                  l.modRemoveHelp,
                  () => decide('remove'),
                ),
                child: Text(
                  l.modRemove,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
