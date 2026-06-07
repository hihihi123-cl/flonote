import 'package:flutter/material.dart';

import 'strings_en.dart';
import 'strings_ru.dart';
import 'strings_zh.dart';

Map<String, Map<String, String>> buildAppLocalizedValues() {
  return {
    'zh': zhLocalizedStrings,
    'en': enLocalizedStrings,
    'ru': ruLocalizedStrings,
  };
}

class AppLocalizations {
  final Locale locale;
  final Map<String, Map<String, String>> _values;

  AppLocalizations(this.locale) : _values = buildAppLocalizedValues();

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  String _langCode() {
    final code = locale.languageCode;
    if (_values.containsKey(code)) return code;
    if (code.startsWith('zh')) return 'zh';
    if (code.startsWith('ru')) return 'ru';
    return 'en';
  }

  String _get(String key) {
    final lang = _langCode();
    return _values[lang]?[key] ??
        _values['en']?[key] ??
        _values['ru']?[key] ??
        _values['zh']?[key] ??
        key;
  }
  
  String get appTitle => _get('appTitle');
  String get appTitleEn => _get('appTitleEn');
  String get home => _get('home');
  String get search => _get('search');
  String get statistics => _get('statistics');
  String get bookManagement => _get('bookManagement');
  String get security => _get('security');
  String get settings => _get('settings');
  String get createEntry => _get('createEntry');
  String get editEntry => _get('editEntry');
  String get deleteEntry => _get('deleteEntry');
  String get pinEntry => _get('pinEntry');
  String get unpinEntry => _get('unpinEntry');
  String get cancel => _get('cancel');
  String get save => _get('save');
  String get confirm => _get('confirm');
  String get delete => _get('delete');
  String get edit => _get('edit');
  String get create => _get('create');
  String get rename => _get('rename');
  String get export => _get('export');
  String get wipeData => _get('wipeData');
  String get wipeDataConfirm => _get('wipeDataConfirm');
  String get wipeDataSuccess => _get('wipeDataSuccess');
  String get exportSuccess => _get('exportSuccess');
  String get exportFailed => _get('exportFailed');
  String get noEntries => _get('noEntries');
  String get noEntriesHint => _get('noEntriesHint');
  String get searchHint => _get('searchHint');
  String get noResults => _get('noResults');
  String get searchHistory => _get('searchHistory');
  String get clearSearchHistory => _get('clearSearchHistory');
  String get clearSearchHistoryConfirm => _get('clearSearchHistoryConfirm');
  String get searchMinCharsHint => _get('searchMinCharsHint');
  String get title => _get('title');
  String get entryUntitled => _get('entryUntitled');
  String get entryDetailFooter => _get('entryDetailFooter');
  String get tagsLabel => _get('tagsLabel');
  String get defaultBookName => _get('defaultBookName');
  String get importAction => _get('importAction');
  String get add => _get('add');
  String get leave => _get('leave');
  String get closePanel => _get('closePanel');
  String get lineNumbers => _get('lineNumbers');
  String get backgroundLabel => _get('backgroundLabel');
  String get todoShort => _get('todoShort');
  String get photo => _get('photo');
  String get recordMic => _get('recordMic');
  String get stop => _get('stop');
  String get emoji => _get('emoji');
  String get hideKeyboard => _get('hideKeyboard');
  String get textStyle => _get('textStyle');
  String get format => _get('format');
  String get tabStyle => _get('tabStyle');
  String get tabSize => _get('tabSize');
  String get tabColor => _get('tabColor');
  String get tabFont => _get('tabFont');
  String get tabParagraph => _get('tabParagraph');
  String get tabMore => _get('tabMore');
  String get textFormatting => _get('textFormatting');
  String get formatBold => _get('formatBold');
  String get formatItalic => _get('formatItalic');
  String get formatPainter => _get('formatPainter');
  String get formatPainterCaptured => _get('formatPainterCaptured');
  String get formatPainterActive => _get('formatPainterActive');
  String get formatPainterActiveSticky => _get('formatPainterActiveSticky');
  String get formatPainterApplied => _get('formatPainterApplied');
  String get formatPainterStickyOn => _get('formatPainterStickyOn');
  String get formatPainterApply => _get('formatPainterApply');
  String get formatUnderline => _get('formatUnderline');
  String get formatStrikethrough => _get('formatStrikethrough');
  String get textColorLabel => _get('textColorLabel');
  String get highlightLabel => _get('highlightLabel');
  String get removeHighlight => _get('removeHighlight');
  String get paragraphStyle => _get('paragraphStyle');
  String get quote => _get('quote');
  String get alignLeft => _get('alignLeft');
  String get alignCenter => _get('alignCenter');
  String get alignRight => _get('alignRight');
  String get alignJustify => _get('alignJustify');
  String get paragraphStyleHint => _get('paragraphStyleHint');
  String get clearFormatting => _get('clearFormatting');
  String get changeBackgroundImage => _get('changeBackgroundImage');
  String get chooseBackgroundImage => _get('chooseBackgroundImage');
  String get discardEditTitle => _get('discardEditTitle');
  String get discardEditMessage => _get('discardEditMessage');
  String get writeSomethingFirst => _get('writeSomethingFirst');
  String get gallery => _get('gallery');
  String get camera => _get('camera');
  String get microphonePermissionRequired => _get('microphonePermissionRequired');
  String get uploadAudio => _get('uploadAudio');
  String get recordAudioAction => _get('recordAudioAction');
  String get addTodo => _get('addTodo');
  String get todoContentHint => _get('todoContentHint');
  String get recording => _get('recording');
  String get presetTags => _get('presetTags');
  String get customTagsLabel => _get('customTagsLabel');
  String get selectedTagsLabel => _get('selectedTagsLabel');
  String get attachments => _get('attachments');
  String get imagesLabel => _get('imagesLabel');
  String get audioLabel => _get('audioLabel');
  String get tasksLabel => _get('tasksLabel');
  String get selectTextFirst => _get('selectTextFirst');
  String get insertEmoji => _get('insertEmoji');
  String get chipImage => _get('chipImage');
  String get chipAudio => _get('chipAudio');
  String get chipTask => _get('chipTask');
  String get noTags => _get('noTags');
  String get longPressToReorder => _get('longPressToReorder');
  String get exportToLocalDesc => _get('exportToLocalDesc');
  String get importBackupTitle => _get('importBackupTitle');
  String get importBackupDesc => _get('importBackupDesc');
  String get wipeDataDesc => _get('wipeDataDesc');
  String get exportDialogMessage => _get('exportDialogMessage');
  String get backupPassword => _get('backupPassword');
  String get backupPasswordConfirm => _get('backupPasswordConfirm');
  String get backupPasswordHint => _get('backupPasswordHint');
  String get backupPasswordMismatch => _get('backupPasswordMismatch');
  String get backupPasswordRequired => _get('backupPasswordRequired');
  String get importPasswordHint => _get('importPasswordHint');
  String get importDeviceBackupHint => _get('importDeviceBackupHint');
  String backupPasswordTooShortMessage(int min) =>
      _get('backupPasswordTooShort').replaceAll('{min}', min.toString());
  String get exporting => _get('exporting');
  String get openFolder => _get('openFolder');
  String get shareBackup => _get('shareBackup');
  String get openFolderFailed => _get('openFolderFailed');
  String get cleanBackupTitle => _get('cleanBackupTitle');
  String get cleanBackupDesc => _get('cleanBackupDesc');
  String get cleanBackupHint => _get('cleanBackupHint');
  String get deleteAllBackups => _get('deleteAllBackups');
  String get deleteBackupConfirm => _get('deleteBackupConfirm');
  String deleteAllBackupsConfirm(int count) =>
      _get('deleteAllBackupsConfirm').replaceAll('{count}', count.toString());
  String cleanBackupSuccess(int count) =>
      _get('cleanBackupSuccess').replaceAll('{count}', count.toString());
  String cleanBackupFailedMessage(String error) => errorMessage('cleanBackupFailed', error);
  String get finalConfirmation => _get('finalConfirmation');
  String get finalWipeConfirm => _get('finalWipeConfirm');
  String get selectBackupFile => _get('selectBackupFile');
  String get pickBackupFile => _get('pickBackupFile');
  String get importPickHint => _get('importPickHint');
  String get localBackupSection => _get('localBackupSection');
  String get exportPublicPathHint => _get('exportPublicPathHint');
  String get exportAppPathHint => _get('exportAppPathHint');
  String get saveBackupAs => _get('saveBackupAs');
  String saveBackupAsSuccess(String path) =>
      _get('saveBackupAsSuccess').replaceAll('{path}', path);
  String get noBackupFiles => _get('noBackupFiles');
  String get exportBackupFirst => _get('exportBackupFirst');
  String get confirmImportTitle => _get('confirmImportTitle');
  String get importReplaceMessage => _get('importReplaceMessage');
  String get importing => _get('importing');
  String get tenThousandUnit => _get('tenThousandUnit');
  String get thousandUnit => _get('thousandUnit');
  String get writeHint => _get('writeHint');
  String get mood => _get('mood');
  String get moodVeryBad => _get('moodVeryBad');
  String get moodBad => _get('moodBad');
  String get moodNeutral => _get('moodNeutral');
  String get moodGood => _get('moodGood');
  String get moodVeryGood => _get('moodVeryGood');
  String get importance => _get('importance');
  String get importanceNormal => _get('importanceNormal');
  String get importanceLow => _get('importanceLow');
  String get importanceMedium => _get('importanceMedium');
  String get importanceHigh => _get('importanceHigh');
  String get importanceCritical => _get('importanceCritical');
  String get addTags => _get('addTags');
  String get tagWork => _get('tagWork');
  String get tagLife => _get('tagLife');
  String get tagStudy => _get('tagStudy');
  String get tagTravel => _get('tagTravel');
  String get tagFood => _get('tagFood');
  String get tagSport => _get('tagSport');
  String get tagReading => _get('tagReading');
  String get tagMusic => _get('tagMusic');
  String get tagMovie => _get('tagMovie');
  String get tagMood => _get('tagMood');
  String get newBook => _get('newBook');
  String get bookName => _get('bookName');
  String get bookNameHint => _get('bookNameHint');
  String get renameBook => _get('renameBook');
  String get newName => _get('newName');
  String get newNameHint => _get('newNameHint');
  String get deleteBook => _get('deleteBook');
  String get deleteBookConfirm => _get('deleteBookConfirm');
  String get deleteConfirm => _get('deleteConfirm');
  String get totalBooks => _get('totalBooks');
  String get totalEntries => _get('totalEntries');
  String get pinnedEntries => _get('pinnedEntries');
  String get recentEntries => _get('recentEntries');
  String get totalCharacters => _get('totalCharacters');
  String get weeklyActivity => _get('weeklyActivity');
  String get privacyProtection => _get('privacyProtection');
  String get authenticate => _get('authenticate');
  String get today => _get('today');
  String get yesterday => _get('yesterday');
  String get monday => _get('monday');
  String get tuesday => _get('tuesday');
  String get wednesday => _get('wednesday');
  String get thursday => _get('thursday');
  String get friday => _get('friday');
  String get saturday => _get('saturday');
  String get sunday => _get('sunday');
  String get theme => _get('theme');
  String get lightTheme => _get('lightTheme');
  String get lightThemeDesc => _get('lightThemeDesc');
  String get darkTheme => _get('darkTheme');
  String get darkThemeDesc => _get('darkThemeDesc');
  String get blackGoldTheme => _get('blackGoldTheme');
  String get blackGoldThemeDesc => _get('blackGoldThemeDesc');
  String get language => _get('language');
  String get chinese => _get('chinese');
  String get english => _get('english');
  String get russian => _get('russian');
  String get about => _get('about');
  String get version => _get('version');
  String get privacyPolicy => _get('privacyPolicy');
  String get display => _get('display');
  String get showLabelsBelowIcons => _get('showLabelsBelowIcons');
  String get showLabelsBelowIconsDesc => _get('showLabelsBelowIconsDesc');
  String get dataExport => _get('dataExport');
  String get dataImport => _get('dataImport');
  String get dataManagement => _get('dataManagement');
  String get backup => _get('backup');
  String get restore => _get('restore');
  String get all => _get('all');
  String get custom => _get('custom');
  String get enterCustomTag => _get('enterCustomTag');
  String get tagNameHint => _get('tagNameHint');
  String get lastUpdated => _get('lastUpdated');
  String get privacyDataStorage => _get('privacyDataStorage');
  String get privacyDataStorageContent => _get('privacyDataStorageContent');
  String get privacyEncryption => _get('privacyEncryption');
  String get privacyEncryptionContent => _get('privacyEncryptionContent');
  String get privacyDefense => _get('privacyDefense');
  String get privacyDefenseContent => _get('privacyDefenseContent');
  String get privacyExport => _get('privacyExport');
  String get privacyExportContent => _get('privacyExportContent');
  String get privacyDelete => _get('privacyDelete');
  String get privacyDeleteContent => _get('privacyDeleteContent');
  String get privacyThirdParty => _get('privacyThirdParty');
  String get privacyThirdPartyContent => _get('privacyThirdPartyContent');
  String get privacyPermissions => _get('privacyPermissions');
  String get privacyPermissionsContent => _get('privacyPermissionsContent');
  String get privacyChildren => _get('privacyChildren');
  String get privacyChildrenContent => _get('privacyChildrenContent');
  String get privacyUpdates => _get('privacyUpdates');
  String get privacyUpdatesContent => _get('privacyUpdatesContent');
  
  String entries(int count) {
    return _get('entries').replaceAll('{count}', count.toString());
  }
  
  String deleteBookConfirmWithName(String name) {
    return _get('deleteBookConfirm').replaceAll('{name}', name);
  }

  String searchResultsCount(int count) {
    return _get('searchResultsCount').replaceAll('{count}', count.toString());
  }

  String fontSizeLabel(num size) {
    return _get('fontSizeLabel').replaceAll('{size}', size.round().toString());
  }

  String charCountLabel(int count) {
    return _get('charCount').replaceAll('{count}', count.toString());
  }

  String itemsCountLabel(int count) {
    return _get('itemsCount').replaceAll('{count}', count.toString());
  }

  String importSuccessCount(int count) {
    return _get('importSuccessCount').replaceAll('{count}', count.toString());
  }

  String pathCopiedMessage(String path) {
    return _get('pathCopied').replaceAll('{path}', path);
  }

  String errorMessage(String key, String error) {
    return _get(key).replaceAll('{error}', error);
  }

  String pickImageFailedMessage(String error) => errorMessage('pickImageFailed', error);
  String pickAudioFailedMessage(String error) => errorMessage('pickAudioFailed', error);
  String recordFailedMessage(String error) => errorMessage('recordFailed', error);
  String stopRecordFailedMessage(String error) => errorMessage('stopRecordFailed', error);
  String exportFailedMessage(String error) => errorMessage('exportFailed', error);
  String importFailedMessage(String error) => errorMessage('importFailedMessage', error);

  String localizeException(Object error) {
    final raw = error.toString().replaceFirst('Exception: ', '');
    final key = switch (raw) {
      'Failed to encode zip file' => 'errZipEncodeFailed',
      'File not found' => 'errFileNotFound',
      'Invalid backup file' => 'errInvalidBackupFile',
      'Invalid backup format' => 'errInvalidBackupFormat',
      'Invalid backup signature' => 'errInvalidBackupSignature',
      'Invalid backup password' => 'errInvalidBackupPassword',
      'Backup password required' => 'errBackupPasswordRequired',
      'Backup password too short' => 'errBackupPasswordTooShort',
      _ => '',
    };
    if (key.isNotEmpty) return _get(key);
    return raw;
  }

  String formatRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(dateTime.year, dateTime.month, dateTime.day);
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final time = '$hour:$minute';

    if (target == today) {
      return _get('relativeTimeToday').replaceAll('{time}', time);
    }

    final yesterday = today.subtract(const Duration(days: 1));
    if (target == yesterday) {
      return _get('relativeTimeYesterday').replaceAll('{time}', time);
    }

    final weekStart = today.subtract(Duration(days: now.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 6));
    if (!target.isBefore(weekStart) && !target.isAfter(weekEnd)) {
      final weekday = weekdayLabel(dateTime.weekday);
      return _get('relativeTimeWeekday')
          .replaceAll('{weekday}', weekday)
          .replaceAll('{time}', time);
    }

    if (dateTime.year == now.year && dateTime.month == now.month) {
      return _get('relativeTimeMonthDay')
          .replaceAll('{month}', dateTime.month.toString())
          .replaceAll('{day}', dateTime.day.toString())
          .replaceAll('{time}', time);
    }

    return _get('relativeTimeFullDate')
        .replaceAll('{year}', dateTime.year.toString())
        .replaceAll('{month}', dateTime.month.toString())
        .replaceAll('{day}', dateTime.day.toString());
  }

  DateTime _dateOnly(DateTime dateTime) =>
      DateTime(dateTime.year, dateTime.month, dateTime.day);

  bool isTimelineToday(DateTime date) {
    final now = DateTime.now();
    return _dateOnly(date) == _dateOnly(now);
  }

  bool isTimelineYesterday(DateTime date) {
    final now = DateTime.now();
    return _dateOnly(date) == _dateOnly(now.subtract(const Duration(days: 1)));
  }

  String formatEntryListTimestamp(DateTime dateTime) {
    final now = DateTime.now();
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final time = '$hour:$minute';

    if (isTimelineToday(dateTime)) return time;

    final month = dateTime.month.toString().padLeft(2, '0');
    final day = dateTime.day.toString().padLeft(2, '0');
    if (dateTime.year != now.year) {
      final shortYear = (dateTime.year % 100).toString().padLeft(2, '0');
      if (locale.languageCode == 'zh') {
        return '$shortYear·$month/$day $time';
      }
      return '$month/$day/$shortYear $time';
    }
    return '$month/$day $time';
  }

  String weekdayLabel(int weekday) {
    return switch (weekday) {
      DateTime.monday => monday,
      DateTime.tuesday => tuesday,
      DateTime.wednesday => wednesday,
      DateTime.thursday => thursday,
      DateTime.friday => friday,
      DateTime.saturday => saturday,
      DateTime.sunday => sunday,
      _ => monday,
    };
  }

  String formatLargeNumber(num value) {
    if (value >= 10000) {
      final scaled = locale.languageCode == 'zh'
          ? (value / 10000).toStringAsFixed(1)
          : (value / 1000).toStringAsFixed(0);
      return '$scaled$tenThousandUnit';
    }
    if (value >= 1000) {
      final scaled = (value / 1000).toStringAsFixed(1);
      return '$scaled$thousandUnit';
    }
    return value.toString();
  }

  String moodLabel(int mood) {
    return switch (mood) {
      1 => moodVeryBad,
      2 => moodBad,
      3 => moodNeutral,
      4 => moodGood,
      5 => moodVeryGood,
      _ => moodNeutral,
    };
  }

  String importanceLabel(int level) {
    return switch (level.clamp(0, 4)) {
      0 => importanceNormal,
      1 => importanceLow,
      2 => importanceMedium,
      3 => importanceHigh,
      4 => importanceCritical,
      _ => importanceNormal,
    };
  }

  String yearMonthLabel(int year, int month, {bool compact = false}) {
    final m = month.toString().padLeft(2, '0');
    if (locale.languageCode == 'zh') {
      return compact ? '$year·$m' : '$year年$m月';
    }
    if (locale.languageCode == 'ru') {
      return compact ? '$m.$year' : '$m/$year';
    }
    return '$m/$year';
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();
  
  @override
  bool isSupported(Locale locale) {
    return ['zh', 'en', 'ru'].contains(locale.languageCode);
  }
  
  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }
  
  @override
  bool shouldReload(_AppLocalizationsDelegate old) => true;
}