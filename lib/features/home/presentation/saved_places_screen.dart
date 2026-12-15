import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/loka_colors.dart';
import '../../../app/theme/loka_spacing.dart';
import '../../../core/widgets/loka_badge.dart';
import '../../../core/widgets/loka_button.dart';
import '../../../core/widgets/loka_card.dart';
import '../../../core/widgets/loka_state_views.dart';
import '../../../core/widgets/loka_text_field.dart';
import '../../../shared/models/place_models.dart';
import 'places_history_controller.dart';

class SavedPlacesScreen extends ConsumerWidget {
  const SavedPlacesScreen({super.key});

  void _openAddPlaceSheet(BuildContext context, WidgetRef ref) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final addressController = TextEditingController();
    var category = PlaceCategory.custom;
    var shareWithCircle = true;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: LokaColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(LokaSpacing.radiusXl),
        ),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                LokaSpacing.lg,
                0,
                LokaSpacing.lg,
                MediaQuery.of(sheetContext).viewInsets.bottom + LokaSpacing.lg,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Add Saved Place',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: LokaSpacing.md),
                    LokaTextField(
                      controller: nameController,
                      label: 'Place Name',
                      hintText: 'Home, Gym, Library...',
                      prefixIcon: Icons.place_outlined,
                      validator: (v) => (v == null || v.trim().length < 2)
                          ? 'Enter a place name.'
                          : null,
                    ),
                    const SizedBox(height: LokaSpacing.sm),
                    LokaTextField(
                      controller: addressController,
                      label: 'Address / Area',
                      hintText: 'Jl. Ganesa No. 10',
                      prefixIcon: Icons.map_outlined,
                      validator: (v) => (v == null || v.trim().length < 3)
                          ? 'Enter an address or area.'
                          : null,
                    ),
                    const SizedBox(height: LokaSpacing.sm),
                    Wrap(
                      spacing: LokaSpacing.xs,
                      children: PlaceCategory.values.map((item) {
                        return ChoiceChip(
                          label: Text(item.name.toUpperCase()),
                          selected: category == item,
                          onSelected: (_) =>
                              setModalState(() => category = item),
                        );
                      }).toList(),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: shareWithCircle,
                      onChanged: (val) =>
                          setModalState(() => shareWithCircle = val),
                      title: const Text('Share arrival alerts with circle'),
                      subtitle: const Text(
                        'Only authorized friends receive geofence alerts.',
                      ),
                    ),
                    const SizedBox(height: LokaSpacing.sm),
                    LokaButton(
                      label: 'Save Place',
                      onPressed: () {
                        if (!(formKey.currentState?.validate() ?? false)) {
                          return;
                        }
                        ref
                            .read(placesHistoryControllerProvider.notifier)
                            .addPlace(
                              name: nameController.text,
                              address: addressController.text,
                              category: category,
                              radiusMeters: 150,
                              isSharedWithCircle: shareWithCircle,
                            );
                        Navigator.of(sheetContext).pop();
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      nameController.dispose();
      addressController.dispose();
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(placesHistoryControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Places & Geofencing'),
        actions: [
          TextButton.icon(
            onPressed: () => _openAddPlaceSheet(context, ref),
            icon: const Icon(Icons.add_location_alt_outlined, size: 18),
            label: const Text('Add'),
          ),
        ],
      ),
      body: ListView(
        padding: LokaSpacing.screenPadding,
        children: [
          LokaCard(
            elevated: false,
            backgroundColor: LokaColors.primarySoft,
            borderColor: LokaColors.primary.withValues(alpha: 0.2),
            child: Row(
              children: [
                const Icon(Icons.radar_rounded, color: LokaColors.primary),
                const SizedBox(width: LokaSpacing.sm),
                Expanded(
                  child: Text(
                    'Sensitive places stay private unless you explicitly share arrival or departure notifications with approved friends.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: LokaColors.textPrimary,
                        ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: LokaSpacing.md),
          if (state.places.isEmpty)
            LokaEmptyView(
              icon: Icons.place_outlined,
              title: 'No Saved Places',
              description:
                  'Add Home, Campus, or Office to receive automatic arrival and departure alerts.',
              actionLabel: 'Add Saved Place',
              onAction: () => _openAddPlaceSheet(context, ref),
            )
          else
            ...state.places.map((place) {
              final icon = switch (place.category) {
                PlaceCategory.home => Icons.home_rounded,
                PlaceCategory.school => Icons.school_rounded,
                PlaceCategory.office => Icons.work_rounded,
                PlaceCategory.custom => Icons.star_rounded,
              };
              return Padding(
                padding: const EdgeInsets.only(bottom: LokaSpacing.md),
                child: LokaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: LokaColors.primarySoft,
                              borderRadius:
                                  BorderRadius.circular(LokaSpacing.radiusMd),
                            ),
                            child: Icon(icon, color: LokaColors.primary),
                          ),
                          const SizedBox(width: LokaSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  place.name,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                Text(
                                  place.address,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          LokaBadge(
                            label: '${place.radiusMeters}m',
                            tone: LokaBadgeTone.neutral,
                          ),
                          IconButton(
                            tooltip: 'Delete place',
                            onPressed: () => ref
                                .read(placesHistoryControllerProvider.notifier)
                                .removePlace(place.id),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: LokaColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: LokaSpacing.xs),
                      const Divider(),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: place.notifyOnArrival,
                        onChanged: (_) => ref
                            .read(placesHistoryControllerProvider.notifier)
                            .togglePlaceArrival(place.id),
                        title: const Text('Arrival Alert'),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: place.notifyOnDeparture,
                        onChanged: (_) => ref
                            .read(placesHistoryControllerProvider.notifier)
                            .togglePlaceDeparture(place.id),
                        title: const Text('Departure Alert'),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: place.isSharedWithCircle,
                        onChanged: (_) => ref
                            .read(placesHistoryControllerProvider.notifier)
                            .togglePlaceShare(place.id),
                        title: const Text('Visible to Authorized Circle'),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
