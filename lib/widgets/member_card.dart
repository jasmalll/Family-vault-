import 'package:flutter/material.dart';
import '../../models/family_member.dart';

class MemberCard extends StatelessWidget {
  final FamilyMember member;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const MemberCard({
    super.key,
    required this.member,
    required this.onTap,
    required this.onLongPress,
  });

  static IconData getIcon(String iconName) {
    switch (iconName) {
      case 'man':
        return Icons.face;
      case 'woman':
        return Icons.face_3;
      case 'boy':
        return Icons.face_6;
      case 'girl':
        return Icons.face_4;
      case 'folder':
        return Icons.folder_shared;
      default:
        return Icons.person;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      onLongPress: onLongPress,
      child: Card(
        color: colors.surfaceContainerLow,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: colors.primaryContainer,
                child: Icon(
                  getIcon(member.iconName),
                  size: 30,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                member.name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Open Vault',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
