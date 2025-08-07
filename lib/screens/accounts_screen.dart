import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_authenticator/screens/manual_add_screen.dart';
import 'package:flutter_authenticator/screens/qr_scanner_screen.dart';
import 'package:flutter_authenticator/utils/storage_utils.dart';
import 'package:flutter_authenticator/widgets/otp_tile.dart';

class AccountsScreen extends StatefulWidget {
  const AccountsScreen({super.key});

  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  Map<String, String> accounts = {};
  Timer? timer;

  @override
  void initState() {
    super.initState();
    loadAccounts();
    timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  Future<void> loadAccounts() async {
    accounts = await getAccounts();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: accounts.isEmpty ? _buildEmptyState() : _buildAccountsList(),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      toolbarHeight: 70,
      actionsPadding: const EdgeInsets.only(right: 12),
      backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
      title: _buildAppBarTitle(),
      centerTitle: false,
      actions: [_buildAddButton(context)],
    );
  }

  RichText _buildAppBarTitle() {
    return RichText(
      text: TextSpan(
        style: const TextStyle(fontFamily: 'Arial'),
        children: [
          TextSpan(
            text: '2F',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color:
                  Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      : Colors.white,
            ),
          ),
          TextSpan(
            text: 'Authenticator',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.normal,
              color:
                  Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey
                      : Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddButton(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => showAddAccountOptions(context),
      mini: true,
      backgroundColor:
          Theme.of(context).brightness == Brightness.dark
              ? Colors.grey[900]
              : Theme.of(context).colorScheme.primary.withOpacity(0.8),
      child: const Icon(Icons.add),
    );
  }

  ListView _buildAccountsList() {
    return ListView(
      children:
          accounts.entries.map((entry) {
            final account = entry.key;
            final data = entry.value.split("::");
            final issuer = data.isNotEmpty ? data[0] : "Unknown";
            final secret = data.length > 1 ? data[1] : "";

            return OtpTile(
              account: account,
              issuer: issuer,
              secret: secret,
              confirmDelete: () async {
                return await showDeleteConfirmationDialog(context, issuer);
              },
              onDelete: () async {
                setState(() {
                  accounts.remove(account);
                });
                try {
                  await deleteAccount(account);
                } catch (error) {
                  if (kDebugMode) {
                    print("Failed to delete account: $error");
                  }
                  loadAccounts();
                }
              },
            );
          }).toList(),
    );
  }

  Widget _buildEmptyState() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.lock_outline,
            size: 80,
            color: isDark ? Colors.white24 : Colors.black26,
          ),
          const SizedBox(height: 16),
          Text(
            'No accounts added yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white60 : Colors.black54,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap + to add your first account',
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.white38 : Colors.black45,
            ),
          ),
        ],
      ),
    );
  }

  void showAddAccountOptions(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? Colors.black : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => _buildAddAccountBottomSheet(context),
    );
  }

  Widget _buildAddAccountBottomSheet(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildAddAccountTitle(context),
          const SizedBox(height: 12),
          _buildScanQROption(context),
          const SizedBox(height: 8),
          _buildManualAddOption(context),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Text _buildAddAccountTitle(BuildContext context) {
    return Text(
      'Add Account',
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.onBackground,
      ),
    );
  }

  Widget _buildScanQROption(BuildContext context) {
    return _buildOption(
      context,
      icon: Icons.qr_code_scanner,
      label: 'Scan QR Code',
      onTap: () async {
        Navigator.pop(context);
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const QRScannerScreen()),
        );
        _handleScanResult(result);
      },
    );
  }

  Widget _buildManualAddOption(BuildContext context) {
    return _buildOption(
      context,
      icon: Icons.keyboard,
      label: 'Add Manually',
      onTap: () async {
        Navigator.pop(context);
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ManualAddScreen()),
        );
        _handleScanResult(result);
      },
    );
  }

  void _handleScanResult(dynamic result) async {
    if (result != null) {
      await saveAccount(result['account'], result['secret'], result['issuer']);
      loadAccounts();
    }
  }

  Widget _buildOption(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[900] : Colors.grey[200],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 26),
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                color: Theme.of(context).colorScheme.onBackground,
              ),
            ),
            const Spacer(),
            Icon(
              Icons.arrow_forward_ios,
              size: 18,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> showDeleteConfirmationDialog(
    BuildContext context,
    String issuer,
  ) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => _buildDeleteDialog(context, issuer),
        ) ??
        false;
  }

  Widget _buildDeleteDialog(BuildContext context, String issuer) {
    return AlertDialog(
      title: Text(
        'Delete Account',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
      content: Text(
        'Are you sure you want to delete the account "$issuer"?',
        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
      ),
      backgroundColor: Theme.of(context).colorScheme.surface,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(foregroundColor: Colors.red),
          child: const Text('Delete'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }
}
