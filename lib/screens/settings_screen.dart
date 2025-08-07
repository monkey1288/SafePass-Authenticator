import 'package:flutter/material.dart';
import 'package:flutter_authenticator/screens/about_screen.dart';
import 'package:flutter_authenticator/utils/backup_utils.dart';
import 'package:flutter_authenticator/utils/storage_utils.dart';
import 'package:flutter_authenticator/utils/theme_provider.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 70,
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        title: Text(
          'Settings',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        centerTitle: false,
      ),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            _buildSectionTitle(context, 'Appearance'),
            const SizedBox(height: 16),
            _buildDarkModeSwitch(context, themeProvider),
            const SizedBox(height: 24),
            _buildSectionTitle(context, 'Data Management'),
            const SizedBox(height: 16),
            _buildDataBackupCard(context),
            const SizedBox(height: 16),
            _buildDataRestoreCard(context),
            const SizedBox(height: 24),
            _buildSectionTitle(context, 'Information'),
            const SizedBox(height: 16),
            _buildAboutCard(context),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
      ),
    );
  }

  Widget _buildDarkModeSwitch(
    BuildContext context,
    ThemeProvider themeProvider,
  ) {
    return Card(
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: ListTile(
          title: Text(
            'Dark Mode',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          ),
          leading: Icon(
            themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
            color: Theme.of(context).colorScheme.primary,
          ),
          trailing: Switch(
            value: themeProvider.isDarkMode,
            onChanged: (_) {
              themeProvider.toggleTheme();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDataBackupCard(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: ListTile(
          title: Text(
            'Export Accounts',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          ),
          subtitle: const Text('Export all authenticator data to a JSON file'),
          leading: Icon(
            Icons.upload_file,
            color: Theme.of(context).colorScheme.primary,
          ),
          onTap: () async {
            _showExportDialog(context);
          },
        ),
      ),
    );
  }

  Widget _buildDataRestoreCard(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: ListTile(
          title: Text(
            'Import Accounts',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          ),
          subtitle: const Text('Restore authenticator data from backup file'),
          leading: Icon(
            Icons.download,
            color: Theme.of(context).colorScheme.primary,
          ),
          onTap: () => _handleImport(context),
        ),
      ),
    );
  }

  Widget _buildAboutCard(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: ListTile(
          title: Text(
            'About',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          ),
          subtitle: const Text('App information and legal documents'),
          leading: Icon(
            Icons.info_outline,
            color: Theme.of(context).colorScheme.primary,
          ),
          trailing: Icon(
            Icons.chevron_right,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AboutScreen()),
            );
          },
        ),
      ),
    );
  }

  // 处理导入流程
  Future<void> _handleImport(BuildContext context) async {
    // 显示导入说明对话框
    final shouldContinue = await _showImportInstructionDialog(context);
    if (!shouldContinue) return;

    // 显示正在选择文件的提示
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Opening file picker...'),
        duration: Duration(seconds: 1),
      ),
    );

    try {
      // 显示解析中对话框
      bool isLoading = true;

      // 在新的 Future 中运行导入操作，以便我们可以先显示对话框
      Future.delayed(const Duration(milliseconds: 300), () async {
        if (!isLoading || !context.mounted) return;
        _showProcessingDialog(context);
      });

      // 导入数据
      final result = await importOtpData(context);

      // 标记加载结束
      isLoading = false;

      // 关闭可能存在的加载对话框
      if (context.mounted && ModalRoute.of(context)?.isCurrent == false) {
        Navigator.of(context).pop();
      }

      if (result && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Accounts imported successfully. Please return to home page to view.',
            ),
          ),
        );
      }
    } catch (e) {
      // 关闭可能存在的加载对话框
      if (context.mounted && ModalRoute.of(context)?.isCurrent == false) {
        Navigator.of(context).pop();
      }

      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Import failed: $e')));
      }
    }
  }

  // 显示文件处理对话框
  void _showProcessingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder:
          (context) => WillPopScope(
            onWillPop: () async => true, // 允许返回键关闭
            child: AlertDialog(
              title: const Text('Processing'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const LinearProgressIndicator(),
                  const SizedBox(height: 16),
                  const Text('Parsing file content...'),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  // 显示导入说明对话框
  Future<bool> _showImportInstructionDialog(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder:
              (context) => AlertDialog(
                title: const Text('Import Accounts'),
                content: const Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'The file picker will open. Please select a backup file with authenticator data.',
                    ),
                    SizedBox(height: 12),
                    Text('Tips:'),
                    Text('• Usually a .json file'),
                    Text(
                      '• To exit file selection, press the back button on your device',
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Continue'),
                  ),
                ],
              ),
        ) ??
        false;
  }

  void _showExportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Export Account Data'),
          content: const Text(
            'Export all authenticator accounts to a JSON file for backup or migration to other devices.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                final filePath = await exportOtpData(context);
                if (filePath != null && context.mounted) {
                  _showExportSuccessDialog(context, filePath);
                }
              },
              child: const Text('Export'),
            ),
          ],
        );
      },
    );
  }

  void _showExportSuccessDialog(BuildContext context, String filePath) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Export Successful'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('File exported successfully to:'),
              const SizedBox(height: 8),
              Text(
                filePath,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _showLoadingDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: true, // 允许点击外部关闭对话框
      builder:
          (context) => AlertDialog(
            content: Row(
              children: [
                const CircularProgressIndicator(),
                const SizedBox(width: 20),
                Expanded(child: Text(message)),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
            ],
          ),
    );
  }
}
