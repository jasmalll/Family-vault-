import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/family_member.dart';
import '../repositories/vault_repository.dart';

final vaultRepositoryProvider = Provider<VaultRepository>((ref) {
  return VaultRepository();
});

final familyMembersProvider =
    AsyncNotifierProvider<FamilyMembersNotifier, List<FamilyMember>>(
        FamilyMembersNotifier.new);

class FamilyMembersNotifier extends AsyncNotifier<List<FamilyMember>> {
  @override
  Future<List<FamilyMember>> build() async {
    return ref.read(vaultRepositoryProvider).getAllMembers();
  }

  Future<void> addMember(String name, String iconName) async {
    final repo = ref.read(vaultRepositoryProvider);
    await repo.addMember(name, iconName);
    state = AsyncData(await repo.getAllMembers());
  }

  Future<void> deleteMember(String memberId) async {
    final repo = ref.read(vaultRepositoryProvider);
    await repo.deleteMember(memberId);
    state = AsyncData(await repo.getAllMembers());
  }
}
