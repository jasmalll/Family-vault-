import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/members_provider.dart';
import 'member_card.dart';

class AddSectionSheet extends ConsumerStatefulWidget {
  const AddSectionSheet({super.key});

  @override
  ConsumerState<AddSectionSheet> createState() => _AddSectionSheetState();
}

class _AddSectionSheetState extends ConsumerState<AddSectionSheet> {
  final _nameController = TextEditingController();
  String _selectedIcon = 'person';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Add New Section',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Section Name (e.g., Sister, Grandfather, Car Docs)',
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            children: ['man', 'woman', 'boy', 'girl', 'folder'].map((icon) {
              return ChoiceChip(
                label: Icon(MemberCard.getIcon(icon)),
                selected: _selectedIcon == icon,
                onSelected: (_) => setState(() => _selectedIcon = icon),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () async {
              if (_nameController.text.trim().isEmpty) return;
              await ref
                  .read(familyMembersProvider.notifier)
                  .addMember(_nameController.text, _selectedIcon);
              if (context.mounted) Navigator.pop(context);
            },
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('Add Section'),
          ),
        ],
      ),
    );
  }
}
