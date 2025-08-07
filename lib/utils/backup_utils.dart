import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_authenticator/utils/storage_utils.dart';

// Export OTP data to JSON file
Future<String?> exportOtpData(BuildContext context) async {
  try {
    // Get all OTP account data
    final accounts = await getAccounts();

    if (accounts.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No accounts to export')));
      return null;
    }

    // Convert data to JSON format
    final jsonData = jsonEncode(accounts);

    // Get application documents directory
    final directory = await getApplicationDocumentsDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final filePath = '${directory.path}/otp_backup_$timestamp.json';

    // Write to file
    final file = File(filePath);
    await file.writeAsString(jsonData);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Account data exported to: $filePath')),
    );

    return filePath;
  } catch (e) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Export failed: $e')));
    return null;
  }
}

// Import OTP data from JSON file
Future<bool> importOtpData(BuildContext context) async {
  try {
    // Open file picker with safer approach
    FilePickerResult? result;

    try {
      // Use simple mode with more context and cancel options
      result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        dialogTitle: 'Select Backup File',
        lockParentWindow: true,
        withData: true, // Load file data directly into memory
        allowCompression: false,
      );
    } catch (e) {
      throw Exception('File picker initialization failed: $e');
    }

    // If user cancelled selection, silently return
    if (result == null || result.files.isEmpty) {
      return false;
    }

    // Check file extension manually
    final file = result.files.first;
    final extension = file.extension?.toLowerCase() ?? '';
    final name = file.name;

    // If not a JSON file, ask user if they want to continue
    if (extension != 'json') {
      final shouldContinue = await _confirmNonJsonFile(context, name);
      if (!shouldContinue) {
        return false;
      }
    }

    // Process file content
    String jsonString;

    // First try to read from byte data (preferred, as it works on all platforms)
    if (file.bytes != null) {
      jsonString = String.fromCharCodes(file.bytes!);
    }
    // If no byte data but path exists, read from file
    else if (file.path != null) {
      final fileObj = File(file.path!);
      if (!await fileObj.exists()) {
        throw Exception('File does not exist: ${file.path}');
      }
      jsonString = await fileObj.readAsString();
    }
    // If both are missing, fail
    else {
      throw Exception('Unable to read file content');
    }

    // Process import data
    return _processImportData(context, jsonString);
  } catch (e) {
    throw Exception('Import failed: $e');
  }
}

// Process imported data
Future<bool> _processImportData(BuildContext context, String jsonString) async {
  try {
    // Parse JSON data
    final Map<String, dynamic> importedData = jsonDecode(jsonString);

    // Confirm import
    bool shouldImport = await _confirmImport(context, importedData.length);
    if (!shouldImport) return false;

    // Import data to storage
    int importedCount = 0;
    for (final entry in importedData.entries) {
      final account = entry.key;
      final value = entry.value;

      if (value is String) {
        final parts = value.split('::');
        if (parts.length >= 2) {
          final issuer = parts[0];
          final secret = parts[1];
          await saveAccount(account, secret, issuer);
          importedCount++;
        }
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Successfully imported $importedCount accounts')),
    );

    return true;
  } catch (e) {
    throw Exception('Failed to process import data: $e');
  }
}

// Confirm import dialog
Future<bool> _confirmImport(BuildContext context, int accountCount) async {
  return await showDialog<bool>(
        context: context,
        builder:
            (context) => AlertDialog(
              title: const Text('Confirm Import'),
              content: Text(
                'About to import $accountCount accounts. Continue?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Import'),
                ),
              ],
            ),
      ) ??
      false;
}

// Non-JSON file confirmation dialog
Future<bool> _confirmNonJsonFile(BuildContext context, String fileName) async {
  return await showDialog<bool>(
        context: context,
        builder:
            (context) => AlertDialog(
              title: const Text('File Type Warning'),
              content: Text(
                'The selected file "$fileName" is not a JSON file.\n\nThis file might not contain valid authenticator backup data. Continue anyway?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Continue'),
                ),
              ],
            ),
      ) ??
      false;
}

// Share exported file
Future<void> shareExportedFile(String filePath) async {
  // Note: This feature would require an additional sharing plugin
  // Such as share_plus plugin
  // Simplified handling here, only providing the file path
}
