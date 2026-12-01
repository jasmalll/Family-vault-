import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/member_document.dart';
import 'members_provider.dart';

final memberDocumentsProvider =
    FutureProvider.family<List<MemberDocument>, String>((ref, memberId) async {
  return ref.read(vaultRepositoryProvider).getDocumentsForMember(memberId);
});
