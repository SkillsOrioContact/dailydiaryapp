import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/google_drive_service.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final GoogleDriveService _driveService = GoogleDriveService();
  bool _isLoading = false;

  void _handleBackup() async {
    setState(() => _isLoading = true);
    await _driveService.backupDatabase();
    setState(() => _isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Backup complete (check console for errors)')));
  }

  void _handleRestore() async {
    setState(() => _isLoading = true);
    await _driveService.restoreDatabase();
    setState(() => _isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Restore complete. Please restart app.')));
  }

  @override
  Widget build(BuildContext context) {
    final isAppLockEnabled = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Settings', style: TextStyle(fontWeight: FontWeight.w300)),
      ),
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.all(16),
            children: [
              _buildSettingSection(
                'Security',
                [
                  isAppLockEnabled.when(
                    data: (enabled) => SwitchListTile(
                      title: Text('Enable App Lock', style: TextStyle(color: Colors.white)),
                      subtitle: Text('Require device authentication to open', style: TextStyle(color: Colors.white54)),
                      activeColor: Colors.tealAccent,
                      value: enabled,
                      onChanged: (val) {
                        ref.read(settingsProvider.notifier).toggleAppLock(val);
                      },
                    ),
                    loading: () => Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Center(child: CircularProgressIndicator(color: Colors.tealAccent)),
                    ),
                    error: (e, st) => ListTile(title: Text('Error loading setting', style: TextStyle(color: Colors.redAccent))),
                  ),
                ],
              ),
              SizedBox(height: 24),
              _buildSettingSection(
                'Google Drive Backup',
                [
                  ListTile(
                    leading: Icon(Icons.cloud_upload_outlined, color: Colors.tealAccent),
                    title: Text('Backup to Drive', style: TextStyle(color: Colors.white)),
                    subtitle: Text('Save your diary to Google Drive', style: TextStyle(color: Colors.white54)),
                    onTap: _handleBackup,
                  ),
                  Divider(color: Colors.white10),
                  ListTile(
                    leading: Icon(Icons.cloud_download_outlined, color: Colors.tealAccent),
                    title: Text('Restore from Drive', style: TextStyle(color: Colors.white)),
                    subtitle: Text('Replace local diary with Drive backup', style: TextStyle(color: Colors.white54)),
                    onTap: _handleRestore,
                  ),
                ],
              ),
            ],
          ),
          if (_isLoading)
            Container(
              color: Colors.black54,
              child: Center(
                child: CircularProgressIndicator(color: Colors.tealAccent),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSettingSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16.0, bottom: 8.0),
          child: Text(
            title.toUpperCase(),
            style: TextStyle(color: Colors.tealAccent, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Color(0xFF2C2C2C),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}
