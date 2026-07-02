import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/sheets/v4.dart' as sheets;
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/record_model.dart';

class SyncService {
  static const String _sheetTitle = 'CRUD App Data';

  static Future<String> syncToGoogleSheets({
    required GoogleSignIn googleSignIn,
    required List<RecordModel> records,
    required String userEmail,
  }) async {
    try {
      final googleUser = googleSignIn.currentUser;
      if (googleUser == null) return 'not_google_user';

      final googleAuth = await googleUser.authentication;
      if (googleAuth.accessToken == null) return 'no_access_token';

      final authClient = _GoogleAuthClient(googleAuth.accessToken!);
      final sheetsApi = sheets.SheetsApi(authClient);
      final driveApi = drive.DriveApi(authClient);

      final prefs = await SharedPreferences.getInstance();
      final prefsKey = 'sheet_id_${userEmail.replaceAll(RegExp(r'[@.]'), '_')}';
      String? spreadsheetId = prefs.getString(prefsKey);

      if (spreadsheetId == null) {
        final newSheet = await sheetsApi.spreadsheets.create(
          sheets.Spreadsheet(
            properties: sheets.SpreadsheetProperties(title: _sheetTitle),
          ),
        );
        spreadsheetId = newSheet.spreadsheetId!;
        await prefs.setString(prefsKey, spreadsheetId);

        await driveApi.permissions.create(
          drive.Permission(type: 'anyone', role: 'reader'),
          spreadsheetId,
        );
      }

      final headerRow = ['ID', 'First Name', 'Last Name', 'Contact No', 'City'];
      final dataRows = records.map((r) => [
        r.id?.toString() ?? '',
        r.firstName,
        r.lastName ?? '',
        r.contactNo.toString(),
        r.city,
      ]).toList();

      final allRows = [headerRow, ...dataRows];

      await sheetsApi.spreadsheets.values.clear(
        sheets.ClearValuesRequest(),
        spreadsheetId,
        'A:Z',
      );

      await sheetsApi.spreadsheets.values.update(
        sheets.ValueRange(values: allRows),
        spreadsheetId,
        'A1',
        valueInputOption: 'RAW',
      );

      return 'success';
    } catch (e) {
      print('Sync error: $e');
      return 'error';
    }
  }
}

class _GoogleAuthClient extends http.BaseClient {
  final String _accessToken;
  final http.Client _client = http.Client();

  _GoogleAuthClient(this._accessToken);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers['Authorization'] = 'Bearer $_accessToken';
    return _client.send(request);
  }
}
