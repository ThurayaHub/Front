part of 'restaurant_details_redesigned_page.dart';

class _BranchPanel extends StatelessWidget {
  final CurrentCoordinates? origin;

  const _BranchPanel({
    required this.origin,
    required this.details,
    required this.onSwitch,
    required this.switching,
  });

  final RestaurantDetailsDto details;
  final ValueChanged<int> onSwitch;
  final bool switching;

  Future<void> _choose(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final id = await showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: context.colors.surface,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.branchSelector, style: context.styles.homeCardTitle),
            const SizedBox(height: AppSpacing.sm),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: details.branches.length,
                itemBuilder: (context, index) {
                  final item = details.branches[index];
                  final selected = item.id == details.branch!.id;
                  final address = l10n.localeName == 'ar'
                      ? item.addressArabic ?? item.address
                      : item.address ?? item.addressArabic;
                  final distance = origin?.distanceKm(
                    item.latitude,
                    item.longitude,
                  );
                  final description = [
                    if (address != null &&
                        address != item.label(l10n.localeName))
                      address,
                    if (distance != null) l10n.branchDistance(distance),
                  ].join(' · ');
                  return ListTile(
                    key: ValueKey('branch-option-${item.id}'),
                    selected: selected,
                    selectedColor: context.colors.primary,
                    leading: const Icon(Icons.location_on_outlined),
                    title: Text(item.label(l10n.localeName)),
                    subtitle: description.isEmpty ? null : Text(description),
                    trailing: selected ? const Icon(Icons.check_rounded) : null,
                    onTap: () => Navigator.pop(context, item.id),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
    if (context.mounted && id != null) onSwitch(id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final branch = details.branch!;
    final name = branch.label(l10n.localeName);
    final multiple = details.branches.length > 1;
    final address = _branchAddress(details, l10n.localeName);
    final city = l10n.localeName == 'ar' ? branch.cityArabic : branch.city;
    final web = RestaurantExternalActions.safeWebUri(branch.website);
    final contacts = <(IconData, String, Uri)>[
      if (branch.phone case final phone?)
        (Icons.phone_outlined, phone, Uri(scheme: 'tel', path: phone)),
      if (branch.email case final email?)
        (Icons.mail_outline, email, Uri(scheme: 'mailto', path: email)),
      if (web != null) (Icons.language_rounded, web.host, web),
    ];
    final hours = branch.hours;
    final local = MaterialLocalizations.of(context);
    String time(int minute) => local.formatTimeOfDay(
      TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (multiple || name.isNotEmpty || details.logoUrl != null)
            Semantics(
              label: multiple ? l10n.branchSelector : null,
              child: ListTile(
                key: const ValueKey('branch-current'),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                tileColor: context.colors.surface,
                leading: details.logoUrl != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox.square(
                          dimension: 40,
                          child: RestaurantImage(
                            source: details.logoUrl,
                            fit: BoxFit.contain,
                          ),
                        ),
                      )
                    : Icon(
                        Icons.storefront_outlined,
                        color: context.colors.primary,
                      ),
                title: Text(
                  name.isEmpty ? details.localizedName(l10n.localeName) : name,
                  style: context.styles.homeCardTitle,
                ),
                dense: true,
                minTileHeight: 48,
                trailing: switching
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : multiple
                    ? const Icon(Icons.expand_more_rounded)
                    : null,
                onTap: multiple ? () => _choose(context) : null,
              ),
            ),
          if (address.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Text(
                [
                  address,
                  if (city != null && !address.contains(city)) city,
                ].join(' · '),
                style: context.styles.detailsCaption,
              ),
            ),
          if (contacts.isNotEmpty || hours != null)
            ExpansionTile(
              key: ValueKey('hours-${branch.id}'),
              tilePadding: EdgeInsets.zero,
              dense: true,
              leading: Icon(
                hours != null ? Icons.schedule_rounded : Icons.phone_outlined,
              ),
              title: Text(
                contacts.isEmpty
                    ? l10n.branchHours
                    : hours == null
                    ? l10n.branchContacts
                    : l10n.branchHoursAndContacts,
                style: context.styles.detailsBody,
              ),
              children: [
                for (final (icon, label, uri) in contacts)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(icon, color: context.colors.primary),
                    title: Text(
                      label,
                      textDirection: TextDirection.ltr,
                      style: context.styles.detailsBody,
                    ),
                    onTap: () => _openContact(context, uri),
                  ),
                if (hours != null && branch.timeZone != null)
                  Text(branch.timeZone!, textDirection: TextDirection.ltr),
                if (hours != null)
                  for (int day = 0; day < 7; day++)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              [
                                l10n.branchSun,
                                l10n.branchMon,
                                l10n.branchTue,
                                l10n.branchWed,
                                l10n.branchThu,
                                l10n.branchFri,
                                l10n.branchSat,
                              ][day],
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                if (!hours.any((h) => h.day == day))
                                  Text(l10n.branchClosed),
                                for (final h in hours.where(
                                  (h) => h.day == day,
                                ))
                                  if (h.nextDay && h.opens == h.closes)
                                    Text(l10n.branchAllDay)
                                  else
                                    Text(
                                      '${time(h.opens)} – ${time(h.closes)}${h.nextDay ? " (${l10n.branchNextDay})" : ""}',
                                      textDirection: TextDirection.ltr,
                                    ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Opens a phone, mail or web contact, or says it can't.
Future<void> _openContact(BuildContext context, Uri uri) async {
  try {
    if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
  } catch (_) {
    // Some platforms have no handler for phone or mail links.
  }
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).branchContactError)),
    );
  }
}

/// The address the branch panel shows; empty without a branch.
String _branchAddress(RestaurantDetailsDto? details, String language) {
  final branch = details?.branch;
  if (details == null || branch == null) return '';
  return language == 'ar'
      ? branch.addressArabic ?? details.address
      : details.address;
}
