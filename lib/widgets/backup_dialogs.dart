import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../providers/journal_provider.dart';
import '../services/export_crypto_service.dart';
import '../utils/backup_export_location.dart';
import '../utils/theme.dart';

enum _BackupTaskStep { form, running, success, error }

class ExportBackupDialog extends StatefulWidget {
  const ExportBackupDialog({
    super.key,
    required this.provider,
    required this.l10n,
  });

  final JournalProvider provider;
  final AppLocalizations l10n;

  @override
  State<ExportBackupDialog> createState() => _ExportBackupDialogState();
}

class _ExportBackupDialogState extends State<ExportBackupDialog> {
  _BackupTaskStep _step = _BackupTaskStep.form;
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _formError;
  String? _exportedFileName;
  String? _exportedFilePath;
  String? _exportDir;
  bool _savedToPublic = false;
  String? _statusMessage;
  String? _failureMessage;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _startExport() async {
    final password = _passwordController.text;
    final confirm = _confirmController.text;
    final l10n = widget.l10n;

    if (password.length < ExportCryptoService.minPasswordLength) {
      setState(() {
        _formError = l10n.backupPasswordTooShortMessage(ExportCryptoService.minPasswordLength);
      });
      return;
    }
    if (password != confirm) {
      setState(() {
        _formError = l10n.backupPasswordMismatch;
      });
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _step = _BackupTaskStep.running;
      _formError = null;
    });

    try {
      final file = await widget.provider.exportToEncryptedZip(password);
      if (!mounted) return;
      setState(() {
        _step = _BackupTaskStep.success;
        _exportedFileName = file.path.split(Platform.pathSeparator).last;
        _exportedFilePath = file.path;
        _exportDir = file.parent.path;
        _savedToPublic = BackupExportLocation.isPersistentPublicPath(file.path);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _step = _BackupTaskStep.error;
        _failureMessage = widget.l10n.exportFailedMessage(widget.l10n.localizeException(e));
      });
    }
  }

  Future<void> _openExportFolder() async {
    final dir = _exportDir;
    if (dir == null) return;

    final opened = await BackupExportLocation.openDirectory(dir);
    if (!mounted) return;

    if (opened) {
      Navigator.pop(context);
      return;
    }

    await Clipboard.setData(ClipboardData(text: dir));
    if (!mounted) return;
    setState(() {
      _statusMessage = widget.l10n.openFolderFailed;
    });
  }

  Future<void> _shareExportFile() async {
    final filePath = _exportedFilePath;
    if (filePath == null) return;

    await BackupExportLocation.shareFile(
      filePath,
      subject: widget.l10n.export,
    );
  }

  Future<void> _saveExportAs() async {
    final filePath = _exportedFilePath;
    final fileName = _exportedFileName;
    if (filePath == null || fileName == null) return;

    final bytes = await File(filePath).readAsBytes();
    final savedPath = await BackupExportLocation.saveBackupAs(bytes, fileName);
    if (!mounted || savedPath == null) return;

    setState(() {
      _statusMessage = widget.l10n.saveBackupAsSuccess(savedPath);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;

    return PopScope(
      canPop: _step != _BackupTaskStep.running,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(
              _step == _BackupTaskStep.error
                  ? Icons.error_outline_rounded
                  : _step == _BackupTaskStep.success
                      ? Icons.check_circle_rounded
                      : Icons.upload_outlined,
              color: _step == _BackupTaskStep.error
                  ? AppTheme.errorColor
                  : _step == _BackupTaskStep.success
                      ? AppTheme.successColor
                      : AppTheme.successColor,
              size: 24,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _step == _BackupTaskStep.success
                    ? l10n.exportSuccess
                    : _step == _BackupTaskStep.error
                        ? l10n.export
                        : l10n.export,
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(child: _buildContent(context)),
        actions: _buildActions(context),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final l10n = widget.l10n;

    switch (_step) {
      case _BackupTaskStep.form:
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.exportDialogMessage),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: l10n.backupPassword,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _confirmController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: l10n.backupPasswordConfirm,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.backupPasswordHint,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            if (_formError != null) ...[
              const SizedBox(height: 10),
              Text(
                _formError!,
                style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        );
      case _BackupTaskStep.running:
        return Row(
          children: [
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 16),
            Expanded(child: Text(l10n.exporting)),
          ],
        );
      case _BackupTaskStep.success:
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_exportedFileName != null)
              Text(
                _exportedFileName!,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            if (_exportDir != null) ...[
              const SizedBox(height: 6),
              Text(
                _exportDir!,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              _savedToPublic ? l10n.exportPublicPathHint : l10n.exportAppPathHint,
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: _savedToPublic
                    ? AppTheme.successColor
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            if (_statusMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                _statusMessage!,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 20),
            if (_exportDir != null)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _openExportFolder,
                  icon: const Icon(Icons.folder_open_outlined, size: 18),
                  label: Text(l10n.openFolder),
                ),
              ),
            if (_exportedFilePath != null) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _shareExportFile,
                  icon: const Icon(Icons.share_outlined, size: 18),
                  label: Text(l10n.shareBackup),
                ),
              ),
              if (!_savedToPublic) ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _saveExportAs,
                    icon: const Icon(Icons.save_alt_outlined, size: 18),
                    label: Text(l10n.saveBackupAs),
                  ),
                ),
              ],
            ],
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.successColor,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(l10n.confirm, style: const TextStyle(color: Colors.white)),
              ),
            ),
          ],
        );
      case _BackupTaskStep.error:
        return Text(_failureMessage ?? l10n.exportFailed);
    }
  }

  List<Widget> _buildActions(BuildContext context) {
    final l10n = widget.l10n;

    switch (_step) {
      case _BackupTaskStep.form:
        return [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          ElevatedButton.icon(
            onPressed: _startExport,
            icon: const Icon(Icons.upload_outlined, color: Colors.white, size: 18),
            label: Text(l10n.export, style: const TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.successColor),
          ),
        ];
      case _BackupTaskStep.running:
        return const [];
      case _BackupTaskStep.success:
        return const [];
      case _BackupTaskStep.error:
        return [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
            child: Text(l10n.confirm, style: const TextStyle(color: Colors.white)),
          ),
        ];
    }
  }
}

class ImportBackupDialog extends StatefulWidget {
  const ImportBackupDialog({
    super.key,
    required this.provider,
    required this.l10n,
    required this.filePath,
    required this.isZip,
    required this.needsPassword,
    required this.isDeviceBackup,
  });

  final JournalProvider provider;
  final AppLocalizations l10n;
  final String filePath;
  final bool isZip;
  final bool needsPassword;
  final bool isDeviceBackup;

  @override
  State<ImportBackupDialog> createState() => _ImportBackupDialogState();
}

class _ImportBackupDialogState extends State<ImportBackupDialog> {
  _BackupTaskStep _step = _BackupTaskStep.form;
  final _passwordController = TextEditingController();
  String? _formError;
  String? _successMessage;
  String? _failureMessage;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _startImport() async {
    final l10n = widget.l10n;
    final password = _passwordController.text;

    if (widget.needsPassword && password.isEmpty) {
      setState(() {
        _formError = l10n.backupPasswordRequired;
      });
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _step = _BackupTaskStep.running;
      _formError = null;
    });

    try {
      final int count;
      if (widget.isZip) {
        count = await widget.provider.importFromZip(
          widget.filePath,
          password: widget.needsPassword ? password : null,
        );
      } else {
        count = await widget.provider.importFromJsonFile(
          widget.filePath,
          password: widget.needsPassword ? password : null,
        );
      }
      if (!mounted) return;
      setState(() {
        _step = _BackupTaskStep.success;
        _successMessage = l10n.importSuccessCount(count);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _step = _BackupTaskStep.error;
        _failureMessage = widget.l10n.importFailedMessage(widget.l10n.localizeException(e));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;

    return PopScope(
      canPop: _step != _BackupTaskStep.running,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(
              _step == _BackupTaskStep.error
                  ? Icons.error_outline_rounded
                  : _step == _BackupTaskStep.success
                      ? Icons.check_circle_rounded
                      : Icons.download_outlined,
              color: _step == _BackupTaskStep.error
                  ? AppTheme.errorColor
                  : _step == _BackupTaskStep.success
                      ? AppTheme.successColor
                      : AppTheme.primaryColor,
              size: 24,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(l10n.confirmImportTitle)),
          ],
        ),
        content: SingleChildScrollView(child: _buildContent(context)),
        actions: _buildActions(context),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final l10n = widget.l10n;

    switch (_step) {
      case _BackupTaskStep.form:
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.importReplaceMessage),
            if (widget.needsPassword) ...[
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: l10n.backupPassword,
                  hintText: l10n.importPasswordHint,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ] else if (widget.isDeviceBackup) ...[
              const SizedBox(height: 12),
              Text(
                l10n.importDeviceBackupHint,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (_formError != null) ...[
              const SizedBox(height: 10),
              Text(
                _formError!,
                style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        );
      case _BackupTaskStep.running:
        return Row(
          children: [
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 16),
            Expanded(child: Text(l10n.importing)),
          ],
        );
      case _BackupTaskStep.success:
        return Text(_successMessage ?? '');
      case _BackupTaskStep.error:
        return Text(_failureMessage ?? '');
    }
  }

  List<Widget> _buildActions(BuildContext context) {
    final l10n = widget.l10n;

    switch (_step) {
      case _BackupTaskStep.form:
        return [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: _startImport,
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor),
            child: Text(l10n.confirm, style: const TextStyle(color: Colors.white)),
          ),
        ];
      case _BackupTaskStep.running:
        return const [];
      case _BackupTaskStep.success:
        return [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.successColor),
            child: Text(l10n.confirm, style: const TextStyle(color: Colors.white)),
          ),
        ];
      case _BackupTaskStep.error:
        return [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
            child: Text(l10n.confirm, style: const TextStyle(color: Colors.white)),
          ),
        ];
    }
  }
}
