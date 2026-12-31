import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../providers/app_state.dart';

class VenuesScreen extends StatefulWidget {
  const VenuesScreen({super.key, required this.state});

  final AppState state;

  @override
  State<VenuesScreen> createState() => _VenuesScreenState();
}

class _VenuesScreenState extends State<VenuesScreen> {
  Future<void> _showAddVenueDialog() async {
    final nameCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final capCtrl = TextEditingController(text: '50');
    final personCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    bool wheelchair = true;
    bool parking = true;
    bool medical = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Add Venue'),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Venue Name'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: addressCtrl,
                    decoration: const InputDecoration(labelText: 'Address'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: capCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Capacity'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: personCtrl,
                    decoration: const InputDecoration(labelText: 'Contact Person'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'Contact Phone'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: notesCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Accessibility Notes'),
                  ),
                  SwitchListTile(
                    title: const Text('Wheelchair Accessible'),
                    value: wheelchair,
                    onChanged: (v) => setDialogState(() => wheelchair = v),
                  ),
                  SwitchListTile(
                    title: const Text('Senior Parking Available'),
                    value: parking,
                    onChanged: (v) => setDialogState(() => parking = v),
                  ),
                  SwitchListTile(
                    title: const Text('On-site Medical Support'),
                    value: medical,
                    onChanged: (v) => setDialogState(() => medical = v),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty || addressCtrl.text.trim().isEmpty) {
                  return;
                }
                await widget.state.addVenue(
                  name: nameCtrl.text.trim(),
                  address: addressCtrl.text.trim(),
                  capacity: int.tryParse(capCtrl.text) ?? 50,
                  wheelchairAccessible: wheelchair,
                  hasParking: parking,
                  hasMedicalSupport: medical,
                  contactPerson: personCtrl.text.trim(),
                  contactPhone: phoneCtrl.text.trim(),
                  notes: notesCtrl.text.trim(),
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final venues = widget.state.venues;

    return Scaffold(
      appBar: AppBar(title: const Text('Venues')),
      floatingActionButton: widget.state.isAdmin
          ? FloatingActionButton.extended(
              onPressed: _showAddVenueDialog,
              icon: const Icon(Icons.add_location_alt_outlined),
              label: const Text('Add Venue'),
            )
          : null,
      body: venues.isEmpty
          ? const Center(child: Text('No venues added yet.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: venues.length,
              itemBuilder: (context, index) {
                final venue = venues[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  venue.name,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ),
                              if (widget.state.isAdmin)
                                IconButton(
                                  icon: Icon(Icons.delete_outline, color: cs.error),
                                  tooltip: 'Delete venue',
                                  onPressed: () =>
                                      widget.state.deleteVenue(venue.id),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.location_on_outlined, size: 18),
                              const SizedBox(width: 6),
                              Expanded(child: Text(venue.address)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.groups_outlined, size: 18),
                              const SizedBox(width: 6),
                              Text('Capacity: ${venue.capacity} guests'),
                            ],
                          ),
                          if (venue.contactPerson.isNotEmpty ||
                              venue.contactPhone.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.phone_outlined, size: 18),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    '${venue.contactPerson} ${venue.contactPhone}'.trim(),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              if (venue.wheelchairAccessible)
                                const Chip(
                                  avatar: Icon(Icons.accessible, size: 16),
                                  label: Text('Wheelchair Access'),
                                ),
                              if (venue.hasParking)
                                const Chip(
                                  avatar: Icon(Icons.local_parking, size: 16),
                                  label: Text('Parking'),
                                ),
                              if (venue.hasMedicalSupport)
                                const Chip(
                                  avatar: Icon(Icons.medical_services_outlined, size: 16),
                                  label: Text('Medical Support'),
                                ),
                            ],
                          ),
                          if (venue.notes.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(
                              venue.notes,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.directions_outlined),
                            label: const Text('Get Directions'),
                            onPressed: () async {
                              final query = Uri.encodeComponent(
                                '${venue.name}, ${venue.address}',
                              );
                              final mapsUrl =
                                  'https://www.google.com/maps/search/?api=1&query=$query';
                              await Clipboard.setData(
                                ClipboardData(text: mapsUrl),
                              );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Directions link copied for ${venue.name}.',
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
