import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/journal_provider.dart';
import '../l10n/app_localizations.dart';
import '../services/export_crypto_service.dart';
import '../utils/theme.dart';
import '../utils/backup_export_location.dart';
import '../widgets/auto_scroll_text.dart';
import '../widgets/flo_note_logo.dart';
import '../widgets/backup_dialogs.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(l10n.settings),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        foregroundColor: Theme.of(context).appBarTheme.foregroundColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
          style: IconButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(context, l10n.theme, Icons.palette_outlined),
            const SizedBox(height: 10),
            _buildThemeSelector(context, l10n),
            const SizedBox(height: 28),
            _buildSectionHeader(context, l10n.language, Icons.language_outlined),
            const SizedBox(height: 10),
            _buildLanguageSelector(context, l10n),
            const SizedBox(height: 28),
            _buildSectionHeader(context, l10n.display, Icons.visibility_outlined),
            const SizedBox(height: 10),
            _buildDisplayOptions(context, l10n),
            const SizedBox(height: 28),
            _buildSectionHeader(context, l10n.dataManagement, Icons.storage_outlined),
            const SizedBox(height: 10),
            _buildDataSection(context, l10n),
            const SizedBox(height: 28),
            _buildSectionHeader(context, l10n.about, Icons.info_outline),
            const SizedBox(height: 10),
            _buildAboutSection(context, l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppTheme.primaryColor, size: 18),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: AutoScrollText(
            text: title,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildThemeSelector(BuildContext context, AppLocalizations l10n) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
              width: 1,
            ),
            boxShadow: AppTheme.softShadow,
          ),
          child: Column(
            children: [
              _buildThemeOption(
                context,
                title: l10n.lightTheme,
                subtitle: l10n.lightThemeDesc,
                icon: Icons.light_mode_outlined,
                isSelected: themeProvider.themeType == AppThemeType.light,
                onTap: () => themeProvider.setLightTheme(),
                color: AppTheme.accentColor,
                themeProvider: themeProvider,
              ),
              Divider(height: 1, color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1)),
              _buildThemeOption(
                context,
                title: l10n.darkTheme,
                subtitle: l10n.darkThemeDesc,
                icon: Icons.dark_mode_outlined,
                isSelected: themeProvider.themeType == AppThemeType.dark,
                onTap: () => themeProvider.setDarkTheme(),
                color: AppTheme.primaryColor,
                themeProvider: themeProvider,
              ),
              Divider(height: 1, color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1)),
              _buildThemeOption(
                context,
                title: l10n.blackGoldTheme,
                subtitle: l10n.blackGoldThemeDesc,
                icon: Icons.diamond_outlined,
                isSelected: themeProvider.themeType == AppThemeType.blackGold,
                onTap: () => themeProvider.setBlackGoldTheme(),
                color: AppTheme.goldPrimary,
                themeProvider: themeProvider,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildThemeOption(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
    required Color color,
    required ThemeProvider themeProvider,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? color.withValues(alpha: 0.15)
                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: isSelected ? color : Theme.of(context).colorScheme.onSurfaceVariant,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected
                            ? Theme.of(context).colorScheme.onSurface
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 14,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageSelector(BuildContext context, AppLocalizations l10n) {
    return Consumer<LocaleProvider>(
      builder: (context, localeProvider, child) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
              width: 1,
            ),
            boxShadow: AppTheme.softShadow,
          ),
          child: Column(
            children: [
              _buildLanguageOption(
                context,
                title: l10n.chinese,
                subtitle: l10n.chinese,
                locale: const Locale('zh'),
                currentLocale: localeProvider.locale,
                onTap: () => localeProvider.setLocale(const Locale('zh')),
              ),
              Divider(height: 1, color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1)),
              _buildLanguageOption(
                context,
                title: l10n.english,
                subtitle: l10n.english,
                locale: const Locale('en'),
                currentLocale: localeProvider.locale,
                onTap: () => localeProvider.setLocale(const Locale('en')),
              ),
              Divider(height: 1, color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1)),
              _buildLanguageOption(
                context,
                title: l10n.russian,
                subtitle: l10n.russian,
                locale: const Locale('ru'),
                currentLocale: localeProvider.locale,
                onTap: () => localeProvider.setLocale(const Locale('ru')),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLanguageOption(
    BuildContext context, {
    required String title,
    required String subtitle,
    required Locale locale,
    required Locale currentLocale,
    required VoidCallback onTap,
  }) {
    final isSelected = locale == currentLocale;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.secondaryColor.withValues(alpha: 0.15)
                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.language_outlined,
                  color: isSelected ? AppTheme.secondaryColor : Theme.of(context).colorScheme.onSurfaceVariant,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected
                            ? Theme.of(context).colorScheme.onSurface
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppTheme.secondaryColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 14,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDisplayOptions(BuildContext context, AppLocalizations l10n) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
              width: 1,
            ),
            boxShadow: AppTheme.softShadow,
          ),
          child: Column(
            children: [
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                secondary: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.label_outline, color: AppTheme.primaryColor, size: 22),
                ),
                title: Text(
                  l10n.showLabelsBelowIcons,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  l10n.showLabelsBelowIconsDesc,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                value: themeProvider.showLabelsBelowIcons,
                onChanged: (value) {
                  themeProvider.setShowLabelsBelowIcons(value);
                  HapticFeedback.lightImpact();
                },
                activeThumbColor: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDataSection(BuildContext context, AppLocalizations l10n) {
    return Consumer<JournalProvider>(
      builder: (context, provider, child) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
              width: 1,
            ),
            boxShadow: AppTheme.softShadow,
          ),
          child: Column(
            children: [
              // 导出备份
              ListTile(
                contentPadding: const EdgeInsets.all(14),
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.successColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.upload_outlined, color: AppTheme.successColor, size: 22),
                ),
                title: Text(
                  l10n.export,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  l10n.exportToLocalDesc,
                  style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
                trailing: Icon(Icons.chevron_right_rounded, size: 20, color: Theme.of(context).colorScheme.onSurfaceVariant),
                onTap: () => _showExportConfirm(context, provider, l10n),
              ),
              Divider(height: 1, color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.08)),
              // 导入备份
              ListTile(
                contentPadding: const EdgeInsets.all(14),
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.download_outlined, color: AppTheme.primaryColor, size: 22),
                ),
                title: Text(
                  l10n.importBackupTitle,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  l10n.importBackupDesc,
                  style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
                trailing: Icon(Icons.chevron_right_rounded, size: 20, color: Theme.of(context).colorScheme.onSurfaceVariant),
                onTap: () => _showImportConfirm(context, provider, l10n),
              ),
              Divider(height: 1, color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.08)),
              // 清理备份
              ListTile(
                contentPadding: const EdgeInsets.all(14),
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.cleaning_services_outlined, color: Theme.of(context).colorScheme.tertiary, size: 22),
                ),
                title: Text(
                  l10n.cleanBackupTitle,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  l10n.cleanBackupDesc,
                  style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
                trailing: Icon(Icons.chevron_right_rounded, size: 20, color: Theme.of(context).colorScheme.onSurfaceVariant),
                onTap: () => _showCleanBackupConfirm(context, l10n),
              ),
              Divider(height: 1, color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.08)),
              // 数据熔毁
              ListTile(
                contentPadding: const EdgeInsets.all(14),
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.errorColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.delete_forever_outlined, color: AppTheme.errorColor, size: 22),
                ),
                title: Text(
                  l10n.wipeData,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.errorColor),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  l10n.wipeDataDesc,
                  style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
                trailing: Icon(Icons.chevron_right_rounded, size: 20, color: Theme.of(context).colorScheme.onSurfaceVariant),
                onTap: () => _showWipeDataConfirm(context, provider, l10n),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showExportConfirm(BuildContext context, JournalProvider provider, AppLocalizations l10n) {
    return showDialog<void>(
      context: context,
      useRootNavigator: true,
      builder: (_) => ExportBackupDialog(provider: provider, l10n: l10n),
    );
  }

  void _showWipeDataConfirm(BuildContext context, JournalProvider provider, AppLocalizations l10n) {
    // 第一次确认
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppTheme.errorColor, size: 24),
            const SizedBox(width: 10),
            Text(l10n.wipeData),
          ],
        ),
        content: Text(l10n.wipeDataConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              // 第二次确认
              _showWipeDataFinalConfirm(context, provider, l10n);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
            child: Text(l10n.confirm, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showWipeDataFinalConfirm(BuildContext context, JournalProvider provider, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.delete_forever_rounded, color: AppTheme.errorColor, size: 24),
            const SizedBox(width: 10),
            Text(l10n.finalConfirmation),
          ],
        ),
        content: Text(
          l10n.finalWipeConfirm,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.pop(ctx);
              await provider.wipeAllData();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(l10n.wipeDataSuccess),
                    backgroundColor: AppTheme.errorColor,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                );
              }
            },
            icon: const Icon(Icons.delete_forever_rounded, color: Colors.white, size: 18),
            label: Text(l10n.wipeData, style: const TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
          ),
        ],
      ),
    );
  }

  void _showCleanBackupConfirm(BuildContext context, AppLocalizations l10n) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CleanBackupSheet(l10n: l10n),
    );
  }

  Future<void> _pickBackupFromDevice(
    BuildContext context,
    JournalProvider provider,
    AppLocalizations l10n,
  ) async {
    final picked = await BackupExportLocation.pickBackupFile();
    if (picked == null || !context.mounted) return;
    await _doImport(context, provider, l10n, picked.path, picked.isZip);
  }

  void _showImportConfirm(BuildContext context, JournalProvider provider, AppLocalizations l10n) async {
    final files = await BackupExportLocation.listBackupFiles();

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(ctx).size.height * 0.6,
        decoration: BoxDecoration(
          color: Theme.of(ctx).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          children: [
            // 顶部栏
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Theme.of(ctx).colorScheme.outline.withValues(alpha: 0.08), width: 1)),
              ),
              child: Row(
                children: [
                  Icon(Icons.download_outlined, color: AppTheme.primaryColor, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.selectBackupFile,
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Theme.of(ctx).colorScheme.onSurface),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(ctx),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Theme.of(ctx).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.close_rounded, size: 16, color: Theme.of(ctx).colorScheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _pickBackupFromDevice(context, provider, l10n);
                      },
                      icon: const Icon(Icons.folder_open_outlined, color: Colors.white, size: 20),
                      label: Text(l10n.pickBackupFile, style: const TextStyle(color: Colors.white)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.importPickHint,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (files.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      l10n.localBackupSection,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(ctx).colorScheme.onSurface,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            // 文件列表
            Expanded(
              child: files.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.folder_open_rounded, size: 48, color: Theme.of(ctx).colorScheme.onSurfaceVariant.withValues(alpha: 0.3)),
                          const SizedBox(height: 12),
                          Text(
                            l10n.noBackupFiles,
                            style: TextStyle(fontSize: 14, color: Theme.of(ctx).colorScheme.onSurfaceVariant),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.exportBackupFirst,
                            style: TextStyle(fontSize: 12, color: Theme.of(ctx).colorScheme.onSurfaceVariant.withValues(alpha: 0.6)),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: files.length,
                      itemBuilder: (ctx, index) {
                        final file = files[index];
                        final fileName = file.path.split('/').last;
                        final isZip = fileName.endsWith('.zip');
                        final stat = file.statSync();
                        final size = (stat.size / 1024).toStringAsFixed(1);
                        final date = stat.modified;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: Theme.of(ctx).colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isZip ? AppTheme.successColor.withValues(alpha: 0.1) : AppTheme.primaryColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                isZip ? Icons.folder_zip_rounded : Icons.description_outlined,
                                color: isZip ? AppTheme.successColor : AppTheme.primaryColor,
                                size: 22,
                              ),
                            ),
                            title: Text(
                              fileName,
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Theme.of(ctx).colorScheme.onSurface),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              '$size KB · ${date.year}/${date.month}/${date.day} ${date.hour}:${date.minute.toString().padLeft(2, '0')}',
                              style: TextStyle(fontSize: 11, color: Theme.of(ctx).colorScheme.onSurfaceVariant),
                            ),
                            trailing: ElevatedButton(
                              onPressed: () {
                                Navigator.pop(ctx);
                                _doImport(context, provider, l10n, file.path, isZip);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryColor,
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              child: Text(
                                l10n.importAction,
                                style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _doImport(BuildContext context, JournalProvider provider, AppLocalizations l10n, String filePath, bool isZip) async {
    int? format;
    try {
      format = await provider.peekBackupFormat(filePath, isZip: isZip);
    } catch (_) {}

    if (!context.mounted) return;

    await showDialog<void>(
      context: context,
      useRootNavigator: true,
      builder: (_) => ImportBackupDialog(
        provider: provider,
        l10n: l10n,
        filePath: filePath,
        isZip: isZip,
        needsPassword: format == ExportCryptoService.formatVersionPassword,
        isDeviceBackup: format == ExportCryptoService.formatVersionDevice,
      ),
    );
  }

  Widget _buildAboutSection(BuildContext context, AppLocalizations l10n) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
          width: 1,
        ),
        boxShadow: AppTheme.softShadow,
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.all(14),
            leading: FloNoteLogo(size: 36),
            title: Text(
              l10n.version,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            subtitle: Text(
              '1.0.0',
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Divider(height: 1, color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1)),
          ListTile(
            contentPadding: const EdgeInsets.all(14),
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.privacy_tip_outlined, color: AppTheme.primaryColor, size: 22),
            ),
            title: Text(
              l10n.privacyPolicy,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            trailing: Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            onTap: () => _showPrivacyPolicy(context, l10n),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context, AppLocalizations l10n) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(ctx).size.height * 0.75,
        decoration: BoxDecoration(
          color: Theme.of(ctx).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          children: [
            // 顶部栏
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Theme.of(ctx).colorScheme.outline.withValues(alpha: 0.08), width: 1)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.privacy_tip_outlined, color: AppTheme.primaryColor, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(l10n.privacyPolicy, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Theme.of(ctx).colorScheme.onSurface)),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(ctx),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Theme.of(ctx).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.close_rounded, size: 16, color: Theme.of(ctx).colorScheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
            // 内容
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _policySection(l10n.privacyDataStorage, l10n.privacyDataStorageContent),
                    _policySection(l10n.privacyEncryption, l10n.privacyEncryptionContent),
                    _policySection(l10n.privacyDefense, l10n.privacyDefenseContent),
                    _policySection(l10n.privacyExport, l10n.privacyExportContent),
                    _policySection(l10n.privacyDelete, l10n.privacyDeleteContent),
                    _policySection(l10n.privacyThirdParty, l10n.privacyThirdPartyContent),
                    _policySection(l10n.privacyPermissions, l10n.privacyPermissionsContent),
                    _policySection(l10n.privacyChildren, l10n.privacyChildrenContent),
                    _policySection(l10n.privacyUpdates, l10n.privacyUpdatesContent),
                    const SizedBox(height: 20),
                    Text(
                      l10n.lastUpdated,
                      style: TextStyle(fontSize: 12, color: Theme.of(ctx).colorScheme.onSurfaceVariant.withValues(alpha: 0.6)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _policySection(String title, String content) {
    return Builder(
      builder: (context) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface)),
            const SizedBox(height: 6),
            Text(content, style: TextStyle(fontSize: 14, height: 1.6, color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}

class _CleanBackupSheet extends StatefulWidget {
  const _CleanBackupSheet({required this.l10n});

  final AppLocalizations l10n;

  @override
  State<_CleanBackupSheet> createState() => _CleanBackupSheetState();
}

class _CleanBackupSheetState extends State<_CleanBackupSheet> {
  List<File> _files = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadFiles();
  }

  Future<void> _loadFiles() async {
    setState(() => _loading = true);
    final files = await BackupExportLocation.listBackupFiles();
    if (!mounted) return;
    setState(() {
      _files = files;
      _loading = false;
    });
  }

  Future<bool> _confirmDelete({required String message}) async {
    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: true,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(widget.l10n.delete),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(widget.l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
            child: Text(widget.l10n.delete, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _deleteFiles(Iterable<String> paths) async {
    try {
      final count = await BackupExportLocation.deleteBackupFiles(paths);
      if (!mounted) return;
      await _loadFiles();
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        useRootNavigator: true,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Text(widget.l10n.cleanBackupSuccess(count)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(widget.l10n.confirm),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        useRootNavigator: true,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Text(widget.l10n.cleanBackupFailedMessage(widget.l10n.localizeException(e))),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(widget.l10n.confirm),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _deleteOne(File file) async {
    if (!await _confirmDelete(message: widget.l10n.deleteBackupConfirm)) return;
    await _deleteFiles([file.path]);
  }

  Future<void> _deleteAll() async {
    if (_files.isEmpty) return;
    if (!await _confirmDelete(message: widget.l10n.deleteAllBackupsConfirm(_files.length))) return;
    await _deleteFiles(_files.map((file) => file.path));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;

    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.08))),
            ),
            child: Row(
              children: [
                Icon(Icons.cleaning_services_outlined, color: Theme.of(context).colorScheme.tertiary, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.cleanBackupTitle,
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface),
                  ),
                ),
                if (_files.isNotEmpty)
                  TextButton(
                    onPressed: _deleteAll,
                    child: Text(
                      l10n.deleteAllBackups,
                      style: TextStyle(color: AppTheme.errorColor, fontWeight: FontWeight.w600),
                    ),
                  ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.close_rounded, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Text(
              l10n.cleanBackupHint,
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _files.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.folder_open_rounded, size: 48, color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.3)),
                            const SizedBox(height: 12),
                            Text(
                              l10n.noBackupFiles,
                              style: TextStyle(fontSize: 14, color: Theme.of(context).colorScheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _files.length,
                        itemBuilder: (context, index) {
                          final file = _files[index];
                          final fileName = file.path.split(Platform.pathSeparator).last;
                          final isZip = fileName.endsWith('.zip');
                          final stat = file.statSync();
                          final size = (stat.size / 1024).toStringAsFixed(1);
                          final date = stat.modified;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: isZip
                                      ? AppTheme.successColor.withValues(alpha: 0.1)
                                      : AppTheme.primaryColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  isZip ? Icons.folder_zip_rounded : Icons.description_outlined,
                                  color: isZip ? AppTheme.successColor : AppTheme.primaryColor,
                                  size: 22,
                                ),
                              ),
                              title: Text(
                                fileName,
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                '$size KB · ${date.year}/${date.month}/${date.day} ${date.hour}:${date.minute.toString().padLeft(2, '0')}',
                                style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant),
                              ),
                              trailing: IconButton(
                                onPressed: () => _deleteOne(file),
                                icon: Icon(Icons.delete_outline_rounded, color: AppTheme.errorColor),
                                tooltip: l10n.delete,
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
