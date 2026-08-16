import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../models/saved_place_model.dart';
import '../../providers/saved_places_provider.dart';
import '../../utils/formatters.dart';
import '../../utils/location_helper.dart';

class SavedPlacesSettingsScreen extends StatefulWidget {
  final String? sharedText;

  const SavedPlacesSettingsScreen({super.key, this.sharedText});

  @override
  State<SavedPlacesSettingsScreen> createState() => _SavedPlacesSettingsScreenState();
}

class _SavedPlacesSettingsScreenState extends State<SavedPlacesSettingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SavedPlacesProvider>().load();
      if (widget.sharedText != null) _handleSharedText(widget.sharedText!);
    });
  }

  Future<void> _handleSharedText(String text) async {
    final messenger = ScaffoldMessenger.of(context);
    final loadingSnackBar = messenger.showSnackBar(
      const SnackBar(content: Text('Finding location…'), duration: Duration(seconds: 15)),
    );

    final name = LocationHelper.extractPlaceName(text) ?? 'Shared Location';
    final sourceUrl = RegExp(r'https?://\S+').firstMatch(text)?.group(0);
    final result = await LocationHelper.parseLocationLink(text);
    loadingSnackBar.close();
    if (!mounted) return;

    if (result == null && mounted) {
      await _showCouldNotParseDialog(text);
    }
    if (!mounted) return;
    await _openEditor(
      context,
      initialName: name,
      initialLat: result?.lat,
      initialLng: result?.lng,
      initialSourceUrl: sourceUrl,
    );
  }

  Future<void> _showCouldNotParseDialog(String rawText) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Couldn't detect coordinates"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Use "Current Location" below to set it manually, or share this text so it can be fixed:'),
            const SizedBox(height: 12),
            Container(
              width: double.maxFinite,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(ctx).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: SelectableText(rawText, style: Theme.of(ctx).textTheme.bodySmall),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: rawText));
              if (ctx.mounted) {
                ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('Copied to clipboard')));
              }
            },
            child: const Text('Copy'),
          ),
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('OK')),
        ],
      ),
    );
  }

  Future<void> _openMap(BuildContext context, SavedPlaceModel place) async {
    if (place.hasLocation) {
      await LocationHelper.openInMaps(context, place.lat!, place.lng!);
    } else if (place.sourceUrl != null) {
      await LocationHelper.openLink(context, place.sourceUrl!);
    }
  }

  Future<void> _openEditor(
    BuildContext context, {
    SavedPlaceModel? existing,
    String? initialName,
    double? initialLat,
    double? initialLng,
    String? initialSourceUrl,
  }) async {
    final nameController = TextEditingController(text: existing?.name ?? initialName ?? '');
    double? selectedLat = existing?.lat ?? initialLat;
    double? selectedLng = existing?.lng ?? initialLng;
    String? selectedUpdatedAt = existing?.updatedAt ?? (initialLat != null ? DateTime.now().toIso8601String() : null);
    final sourceUrl = existing?.sourceUrl ?? initialSourceUrl;
    bool locating = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: 20 + MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      existing == null ? 'Add Place' : 'Edit Place',
                      style: Theme.of(ctx).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nameController,
                      autofocus: initialName != null,
                      decoration: const InputDecoration(labelText: 'Place Name'),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      selectedLat != null && selectedLng != null
                          ? 'Location set · ${Formatters.dayMonthYear(DateTime.parse(selectedUpdatedAt!))} · ${Formatters.time(DateTime.parse(selectedUpdatedAt!))}'
                          : sourceUrl != null
                              ? 'Exact coordinates not found, but the shared link is saved and will open correctly'
                              : 'No location set yet',
                      style: Theme.of(ctx).textTheme.bodySmall?.copyWith(color: Colors.grey),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: locating
                          ? null
                          : () async {
                              setSheetState(() => locating = true);
                              final position = await LocationHelper.getCurrentPosition(ctx);
                              setSheetState(() {
                                locating = false;
                                if (position != null) {
                                  selectedLat = position.latitude;
                                  selectedLng = position.longitude;
                                  selectedUpdatedAt = DateTime.now().toIso8601String();
                                }
                              });
                            },
                      icon: locating
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.my_location),
                      label: Text(selectedLat == null ? 'Use Current Location' : 'Update to Current Location'),
                      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () async {
                        final name = nameController.text.trim();
                        if (name.isEmpty) return;
                        final provider = ctx.read<SavedPlacesProvider>();
                        if (existing == null) {
                          await provider.addPlace(
                            SavedPlaceModel(
                              name: name,
                              icon: Icons.place_outlined.codePoint,
                              lat: selectedLat,
                              lng: selectedLng,
                              updatedAt: selectedUpdatedAt,
                              sourceUrl: sourceUrl,
                            ),
                          );
                        } else {
                          await provider.updatePlace(
                            existing.copyWith(
                              name: name,
                              lat: selectedLat,
                              lng: selectedLng,
                              updatedAt: selectedUpdatedAt,
                              sourceUrl: sourceUrl,
                            ),
                          );
                        }
                        if (ctx.mounted) Navigator.of(ctx).pop();
                      },
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                      child: const Text('Save'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, SavedPlaceModel place) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Place'),
        content: Text('Delete "${place.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true && place.id != null && context.mounted) {
      await context.read<SavedPlacesProvider>().deletePlace(place.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final places = context.watch<SavedPlacesProvider>().places;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Places'),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: () => _openEditor(context)),
        ],
      ),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: places.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, i) {
            final p = places[i];
            return Card(
              child: ListTile(
                onTap: () => _openEditor(context, existing: p),
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
                  child: Icon(p.iconData, color: Theme.of(context).colorScheme.primary),
                ),
                title: Text(p.name),
                subtitle: Text(
                  p.canShowMap ? 'Tap the map icon to open in Google Maps' : 'No location set',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.map_outlined, size: 20),
                      onPressed: p.canShowMap ? () => _openMap(context, p) : null,
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 20),
                      onPressed: () => _confirmDelete(context, p),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
