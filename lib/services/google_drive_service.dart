import 'dart:io';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import '../database/database_helper.dart';

class GoogleAuthClient extends http.BaseClient {
  final Map<String, String> _headers;
  final http.Client _client = http.Client();

  GoogleAuthClient(this._headers);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    return _client.send(request..headers.addAll(_headers));
  }
}

class GoogleDriveService {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [drive.DriveApi.driveFileScope],
  );

  Future<drive.DriveApi?> _getDriveApi() async {
    final GoogleSignInAccount? account = await _googleSignIn.signIn();
    if (account == null) return null;

    final authHeaders = await account.authHeaders;
    final authenticateClient = GoogleAuthClient(authHeaders);
    return drive.DriveApi(authenticateClient);
  }

  Future<void> backupDatabase() async {
    try {
      final driveApi = await _getDriveApi();
      if (driveApi == null) {
        print("User canceled Google Sign In");
        return;
      }

      final dbPath = await DatabaseHelper.instance.getDatabasePath();
      final file = File(dbPath);

      if (!await file.exists()) {
        print("Database file not found!");
        return;
      }

      // Check if backup already exists
      final query = "name = 'dailydiary_backup.db' and trashed = false";
      final fileList = await driveApi.files.list(q: query);

      final driveFile = drive.File()..name = 'dailydiary_backup.db';
      final media = drive.Media(file.openRead(), file.lengthSync());

      if (fileList.files != null && fileList.files!.isNotEmpty) {
        // Update existing file
        final fileId = fileList.files!.first.id!;
        await driveApi.files.update(driveFile, fileId, uploadMedia: media);
        print("Database backup updated successfully on Google Drive.");
      } else {
        // Create new file
        await driveApi.files.create(driveFile, uploadMedia: media);
        print("Database backed up successfully to Google Drive.");
      }
    } catch (e) {
      print("Error backing up to Google Drive: $e");
    }
  }

  Future<void> restoreDatabase() async {
    try {
      final driveApi = await _getDriveApi();
      if (driveApi == null) {
        print("User canceled Google Sign In");
        return;
      }

      final query = "name = 'dailydiary_backup.db' and trashed = false";
      final fileList = await driveApi.files.list(q: query);

      if (fileList.files == null || fileList.files!.isEmpty) {
        print("No backup found on Google Drive.");
        return;
      }

      final fileId = fileList.files!.first.id!;
      final drive.Media response = await driveApi.files.get(fileId, downloadOptions: drive.DownloadOptions.fullMedia) as drive.Media;

      // Ensure database connection is closed before overwriting
      await DatabaseHelper.instance.close();

      final dbPath = await DatabaseHelper.instance.getDatabasePath();
      final file = File(dbPath);

      final List<int> dataStore = [];
      await response.stream.forEach((data) {
        dataStore.addAll(data);
      });
      await file.writeAsBytes(dataStore);

      // Nullify the instance to force it to re-open on next request
      DatabaseHelper.instance.forceReopen();

      print("Database restored successfully from Google Drive.");
    } catch (e) {
      print("Error restoring from Google Drive: $e");
    }
  }
}
