import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../providers/category_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/part_provider.dart';
import '../../providers/stock_movement_provider.dart';
import '../../services/api_config.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isExporting = false;
  bool _isImporting = false;

  Future<void> _exportBackup() async {
    setState(() => _isExporting = true);
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/backup/export'),
      );

      if (response.statusCode != 200) {
        _showSnackBar('Export failed. Server returned ${response.statusCode}.', isError: true);
        return;
      }

      final timestamp = DateFormat('yyyy-MM-dd_HH-mm').format(DateTime.now());
      final defaultName = 'inventory_backup_$timestamp.json';

      final outputPath = await FilePicker.saveFile(
        dialogTitle: 'Save Backup File',
        fileName: defaultName,
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (outputPath == null) return; // user cancelled

      final file = File(outputPath);
      // Pretty-print the JSON for readability
      final prettyJson = const JsonEncoder.withIndent('  ').convert(
        jsonDecode(response.body),
      );
      await file.writeAsString(prettyJson);

      if (!mounted) return;
      _showSnackBar('Backup saved successfully!');
    } catch (e) {
      _showSnackBar('Could not export backup. Please try again.', isError: true);
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _importBackup() async {
    // Confirm before wiping all data
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restore Backup'),
        content: const Text(
          'This will replace ALL existing data with the contents of the backup file. '
          'This action cannot be undone.\n\nAre you sure you want to continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade600,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Restore'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isImporting = true);
    try {
      final result = await FilePicker.pickFiles(
        dialogTitle: 'Select Backup File',
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result == null || result.files.single.path == null) return;

      final file = File(result.files.single.path!);
      final contents = await file.readAsString();

      // Validate JSON structure before sending
      final data = jsonDecode(contents);
      if (data is! Map ||
          !data.containsKey('categories') ||
          !data.containsKey('parts') ||
          !data.containsKey('stock_movements')) {
        _showSnackBar(
          'Invalid backup file. Expected categories, parts, and stock_movements.',
          isError: true,
        );
        return;
      }

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/backup/import'),
        headers: ApiConfig.headers,
        body: contents,
      );

      if (response.statusCode != 200) {
        _showSnackBar('Import failed. Server returned ${response.statusCode}.', isError: true);
        return;
      }

      if (!mounted) return;

      // Reload all providers to reflect the restored data
      context.read<CategoryProvider>().loadCategories();
      context.read<PartProvider>().loadParts();
      context.read<StockMovementProvider>().loadAllMovements();
      context.read<DashboardProvider>().loadAll();

      _showSnackBar('Backup restored successfully!');
    } catch (e) {
      _showSnackBar('Could not import backup. Please try again.', isError: true);
    } finally {
      if (mounted) setState(() => _isImporting = false);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade600 : const Color(0xFF4F46E5),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // ── Database Management Card ──
          _SettingsSection(
            icon: Icons.storage_rounded,
            title: 'Database Management',
            subtitle: 'Export or restore your inventory data',
            children: [
              _ActionTile(
                icon: Icons.upload_file_rounded,
                iconColor: const Color(0xFF4F46E5),
                title: 'Export Backup',
                subtitle: 'Save all categories, parts, and movements as a JSON file',
                isLoading: _isExporting,
                onTap: _isExporting ? null : _exportBackup,
              ),
              const Divider(height: 1),
              _ActionTile(
                icon: Icons.download_rounded,
                iconColor: Colors.orange.shade700,
                title: 'Restore Backup',
                subtitle: 'Import a previously exported backup file',
                isLoading: _isImporting,
                onTap: _isImporting ? null : _importBackup,
              ),
            ],
          ),
          const SizedBox(height: 24),
          // ── About Card ──
          _SettingsSection(
            icon: Icons.info_outline_rounded,
            title: 'About',
            subtitle: 'Application information',
            children: [
              ListTile(
                title: Text(
                  'Inventory Management System',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                subtitle: const Text('Version 1.0.0'),
                leading: const Icon(Icons.inventory_rounded, color: Color(0xFF4F46E5)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Reusable section card ──
class _SettingsSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final List<Widget> children;

  const _SettingsSection({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Row(
              children: [
                Icon(icon, color: const Color(0xFF4F46E5), size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ...children,
        ],
      ),
    );
  }
}

// ── Reusable action tile ──
class _ActionTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool isLoading;
  final VoidCallback? onTap;

  const _ActionTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.isLoading = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: iconColor.withAlpha(25),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: theme.textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onSurface,
        ),
      ),
      subtitle: Text(subtitle),
      trailing: isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(Icons.chevron_right_rounded, color: Colors.grey.shade400),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    );
  }
}
