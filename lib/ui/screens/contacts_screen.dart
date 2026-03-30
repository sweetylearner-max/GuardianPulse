import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../theme/theme.dart';
import '../viewmodel/guardian_viewmodel.dart';
import '../../data/db/guardian_database.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  void _showAddDialog(BuildContext context, GuardianViewModel vm) {
    final nameCtrl  = TextEditingController();
    final phoneCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Trusted Contact'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Name',
                prefixIcon: Icon(Icons.person),
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneCtrl,
              decoration: const InputDecoration(
                labelText: 'Phone number',
                prefixIcon: Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-\s]'))],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (nameCtrl.text.trim().isNotEmpty &&
                  phoneCtrl.text.trim().isNotEmpty) {
                vm.addContact(nameCtrl.text.trim(), phoneCtrl.text.trim());
                Navigator.pop(ctx);
              }
            },
            child: const Text(
              'Add',
              style: TextStyle(color: guardianTeal, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GuardianViewModel>();

    return Scaffold(
      backgroundColor: guardianDark,
      appBar: AppBar(
        title: const Text('Trusted Contacts'),
        actions: [
          IconButton(
            onPressed: () => _showAddDialog(context, vm),
            icon: const Icon(Icons.person_add, color: guardianTeal),
          ),
        ],
      ),
      body: vm.contacts.isEmpty
          ? _buildEmpty(context, vm)
          : _buildList(context, vm),
    );
  }

  Widget _buildEmpty(BuildContext context, GuardianViewModel vm) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.person_off, color: textSecondary, size: 64),
          const SizedBox(height: 12),
          const Text(
            'No trusted contacts yet',
            style: TextStyle(color: textSecondary, fontSize: 16),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add contacts who will receive\nSMS alerts in an emergency',
            textAlign: TextAlign.center,
            style: TextStyle(color: textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => _showAddDialog(context, vm),
            icon: const Icon(Icons.add),
            label: const Text('Add Contact'),
          ),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context, GuardianViewModel vm) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: vm.contacts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (ctx, i) => _ContactItem(
        contact: vm.contacts[i],
        onDelete: () => vm.deleteContact(vm.contacts[i]),
      ),
    );
  }
}

class _ContactItem extends StatelessWidget {
  final ContactEntity contact;
  final VoidCallback onDelete;

  const _ContactItem({required this.contact, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: guardianCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 21,
            backgroundColor: guardianPurple.withOpacity(0.2),
            child: Text(
              contact.name.characters.first.toUpperCase(),
              style: const TextStyle(
                color: guardianPurple,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contact.name,
                  style: const TextStyle(
                    color: textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  contact.phone,
                  style: const TextStyle(color: textSecondary, fontSize: 13),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Remove contact?'),
                  content: Text(
                    '${contact.name} will no longer receive emergency alerts.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        onDelete();
                        Navigator.pop(ctx);
                      },
                      child: const Text(
                        'Remove',
                        style: TextStyle(color: guardianRed),
                      ),
                    ),
                  ],
                ),
              );
            },
            icon: Icon(
              Icons.delete_outline,
              color: guardianRed.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }
}
