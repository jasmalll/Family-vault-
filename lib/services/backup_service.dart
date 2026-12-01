import 'dart:io';
import 'package:archive/archive_io.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../core/constants/app_constants.dart';
import 'local_db_service.dart';

class BackupService {
  static Future<void> exportBackup() async {
    final appDir = await getApplicationDocumentsDirectory();
    final tempDir = await getTemporaryDirectory();

    final dbFile = File(p.join(appDir.path, AppConstants.dbName));
    final filesDir = Directory(p.join(appDir.path, AppConstants.vaultFilesFolder));

    final dateStamp = DateTime.now().toIso8601String().split('T').first;
    final zipPath = p.join(tempDir.path, 'FamilyVault_Backup_$dateStamp.zip');

    final encoder = ZipFileEncoder();
    encoder.create(zipPath);

    if (await dbFile.exists()) {
      await encoder.addFile(dbFile, AppConstants.dbName);
    }
    if (await filesDir.exists()) {
      await encoder.addDirectory(filesDir);
    }
    encoder.close();

    await Share.shareXFiles(
      [XFile(zipPath)],
      text: 'Family Vault Backup ($dateStamp)',
    );
  }

  static Future<bool> restoreBackup() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['zip'],
    );
    if (result == null || result.files.single.path == null) return false;

    final zipFile = File(result.files.single.path!);
    final bytes = await zipFile.readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes);

    await LocalDbService.closeDb();
    final appDir = await getApplicationDocumentsDirectory();

    for (final item in archive) {
      final outPath = p.join(appDir.path, item.name);
      if (item.isFile) {
        final outFile = File(outPath);
        await outFile.create(recursive: true);
        await outFile.writeAsBytes(item.content as List<int>);
      } else {
        await Directory(outPath).create(recursive: true);
      }
    }

    await LocalDbService.database;
    return true;
  }
}
