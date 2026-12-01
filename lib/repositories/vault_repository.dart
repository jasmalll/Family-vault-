import 'dart:io';
import 'package:path/path.dart' as p;
import '../models/family_member.dart';
import '../models/member_document.dart';
import '../services/local_db_service.dart';

class VaultRepository {
  Future<List<FamilyMember>> getAllMembers() async {
    final db = await LocalDbService.database;
    final rows = await db.query(
      'family_members',
      orderBy: 'created_at ASC',
    );
    return rows.map((e) => FamilyMember.fromMap(e)).toList();
  }

  Future<void> addMember(String name, String iconName) async {
    final db = await LocalDbService.database;
    final member = FamilyMember(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name.trim(),
      iconName: iconName,
      createdAt: DateTime.now(),
    );
    await db.insert('family_members', member.toMap());
  }

  Future<void> deleteMember(String memberId) async {
    final docs = await getDocumentsForMember(memberId);
    for (final doc in docs) {
      if (doc.fileName != null) {
        await LocalDbService.deleteLocalFile(doc.fileName!);
      }
    }
    final db = await LocalDbService.database;
    await db.delete('family_members', where: 'id = ?', whereArgs: [memberId]);
  }

  Future<List<MemberDocument>> getDocumentsForMember(String memberId) async {
    final db = await LocalDbService.database;
    final rows = await db.query(
      'member_documents',
      where: 'member_id = ?',
      whereArgs: [memberId],
      orderBy: 'created_at DESC',
    );
    return rows.map((e) => MemberDocument.fromMap(e)).toList();
  }

  Future<void> addDocument({
    required String memberId,
    required String title,
    String? notes,
    File? file,
  }) async {
    String fileType = 'note';
    String? savedFileName;

    if (file != null) {
      final ext = p.extension(file.path).toLowerCase();
      fileType = ext == '.pdf' ? 'pdf' : 'image';
      savedFileName = await LocalDbService.saveFileLocally(file);
    }

    final doc = MemberDocument(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      memberId: memberId,
      title: title.trim(),
      fileType: fileType,
      fileName: savedFileName,
      textData: (notes == null || notes.trim().isEmpty) ? null : notes.trim(),
      createdAt: DateTime.now(),
    );

    final db = await LocalDbService.database;
    await db.insert('member_documents', doc.toMap());
  }

  Future<void> deleteDocument(MemberDocument doc) async {
    if (doc.fileName != null) {
      await LocalDbService.deleteLocalFile(doc.fileName!);
    }
    final db = await LocalDbService.database;
    await db.delete('member_documents', where: 'id = ?', whereArgs: [doc.id]);
  }
}
