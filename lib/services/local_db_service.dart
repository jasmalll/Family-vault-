import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../core/constants/app_constants.dart';

class LocalDbService {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final dir = await getApplicationDocumentsDirectory();
    final dbPath = p.join(dir.path, AppConstants.dbName);

    return await openDatabase(
      dbPath,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE family_members (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            icon_name TEXT DEFAULT 'person',
            created_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE member_documents (
            id TEXT PRIMARY KEY,
            member_id TEXT NOT NULL,
            title TEXT NOT NULL,
            file_type TEXT NOT NULL,
            file_name TEXT,
            text_data TEXT,
            created_at TEXT NOT NULL,
            FOREIGN KEY (member_id) REFERENCES family_members (id) ON DELETE CASCADE
          )
        ''');

        final now = DateTime.now().toIso8601String();
        final defaultMembers = [
          {'id': 'default_1', 'name': 'Father', 'icon_name': 'man', 'created_at': now},
          {'id': 'default_2', 'name': 'Mother', 'icon_name': 'woman', 'created_at': now},
          {'id': 'default_3', 'name': 'Brother 1', 'icon_name': 'boy', 'created_at': now},
          {'id': 'default_4', 'name': 'Brother 2', 'icon_name': 'boy', 'created_at': now},
        ];

        for (final member in defaultMembers) {
          await db.insert('family_members', member);
        }
      },
    );
  }

  static Future<void> closeDb() async {
    if (_db != null) {
      await _db!.close();
      _db = null;
    }
  }

  static Future<String> saveFileLocally(File sourceFile) async {
    final dir = await getApplicationDocumentsDirectory();
    final vaultDir = Directory(p.join(dir.path, AppConstants.vaultFilesFolder));
    if (!await vaultDir.exists()) {
      await vaultDir.create(recursive: true);
    }

    final ext = p.extension(sourceFile.path).toLowerCase();
    final uniqueFileName = '${DateTime.now().millisecondsSinceEpoch}$ext';
    final destinationPath = p.join(vaultDir.path, uniqueFileName);

    await sourceFile.copy(destinationPath);
    return uniqueFileName;
  }

  static Future<File> getLocalFile(String fileName) async {
    final dir = await getApplicationDocumentsDirectory();
    return File(p.join(dir.path, AppConstants.vaultFilesFolder, fileName));
  }

  static Future<void> deleteLocalFile(String fileName) async {
    final file = await getLocalFile(fileName);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
