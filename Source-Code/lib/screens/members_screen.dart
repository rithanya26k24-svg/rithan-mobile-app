import 'package:flutter/material.dart';

import '../models/attendance_model.dart';
import '../models/user_model.dart';
import '../providers/app_state.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key, required this.state});

  final AppState state;

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    if (!widget.state.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Members')),
        body: const Center(
          child: Text('Access restricted to authorized administrators.'),
        ),
      );
    }

    final cs = Theme.of(context).colorScheme;
    final query = _search.trim().toLowerCase();
    final users = widget.state.users.where((u) {
      if (query.isEmpty) return true;
      return u.fullName.toLowerCase().contains(query) ||
          u.email.toLowerCase().contains(query) ||
          u.phone.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Members')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search by name, email, or phone...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _search = v),
            ),
          ),
          Expanded(
            child: users.isEmpty
                ? const Center(child: Text('No matching members found.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: users.length,
                    itemBuilder: (context, index) {
                      final u = users[index];
                      final isSelf = u.id == widget.state.currentUser?.id;
                      final records = widget.state.attendanceForUser(u.id);
                      final attended = records
                          .where((r) => r.status == AttendanceStatus.present)
                          .length;
                      final joinedEvents = widget.state.events
                          .where((e) => e.isUserRegistered(u.id))
                          .length;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: u.isAdmin
                                          ? cs.secondaryContainer
                                          : cs.primaryContainer,
                                      child: Icon(
                                        u.isAdmin
                                            ? Icons.admin_panel_settings
                                            : Icons.person,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            u.fullName,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium,
                                          ),
                                          Text(u.email),
                                        ],
                                      ),
                                    ),
                                    Chip(
                                      label: Text(
                                        u.isAdmin ? 'ADMIN' : 'MEMBER',
                                        style: const TextStyle(fontSize: 11),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                if (u.phone.isNotEmpty)
                                  Text('Phone: ${u.phone}'),
                                if (u.emergencyContact.isNotEmpty)
                                  Text('Emergency: ${u.emergencyContact}'),
                                const SizedBox(height: 6),
                                Text(
                                  'Participation: $joinedEvents events joined • $attended marked present',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(color: cs.primary),
                                ),
                                if (!isSelf) ...[
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    children: [
                                      OutlinedButton.icon(
                                        icon: Icon(
                                          u.isAdmin
                                              ? Icons.person_outline
                                              : Icons.admin_panel_settings_outlined,
                                          size: 18,
                                        ),
                                        label: Text(
                                          u.isAdmin
                                              ? 'Set Member'
                                              : 'Make Admin',
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          minimumSize: const Size(140, 40),
                                        ),
                                        onPressed: () =>
                                            widget.state.setUserRole(
                                          u.id,
                                          u.isAdmin
                                              ? UserRole.member
                                              : UserRole.admin,
                                        ),
                                      ),
                                      TextButton.icon(
                                        icon: Icon(
                                          Icons.delete_outline,
                                          color: cs.error,
                                          size: 18,
                                        ),
                                        label: Text(
                                          'Remove',
                                          style: TextStyle(color: cs.error),
                                        ),
                                        onPressed: () =>
                                            widget.state.removeMember(u.id),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
