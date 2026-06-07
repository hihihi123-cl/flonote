import 'dart:convert';
import 'dart:io';
import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import '../models/journal_book.dart';
import '../models/journal_entry.dart';
import '../models/media_attachment.dart';
import '../services/hive_database_service.dart';
import '../services/secure_storage_service.dart';
import '../services/export_crypto_service.dart';
import '../services/backup_media_service.dart';
import '../utils/backup_export_location.dart';
import '../utils/content_preview_utils.dart';
import '../utils/date_key.dart';

class JournalProvider with ChangeNotifier {
  final HiveDatabaseService _databaseService;
  final SecureStorageService _secureStorageService;
  
  List<JournalBook> _books = [];
  String? _currentBookId;
  List<JournalEntry> _currentEntries = [];
  final Map<String, List<JournalEntry>> _entriesByDateKey = {};
  final Map<String, int> _dateEntryCounts = {};
  final Map<String, int> _entryCountByBook = {};
  int _entriesVersion = 0;
  bool _isLoading = false;
  String _defaultBookName = HiveDatabaseService.fallbackDefaultBookName;
  
  JournalProvider(this._databaseService, this._secureStorageService);
  
  List<JournalBook> get books => _books;
  String? get currentBookId => _currentBookId;
  List<JournalEntry> get currentEntries => _currentEntries;
  Map<String, int> get dateEntryCounts => _dateEntryCounts;
  int get entriesVersion => _entriesVersion;
  bool get isLoading => _isLoading;

  List<JournalEntry> entriesForDateKey(String? dateKey) {
    if (dateKey == null) return _currentEntries;
    return _entriesByDateKey[dateKey] ?? const [];
  }

  int entryCountForMonth(int year, int month) {
    final prefix = '$year-${month < 10 ? '0$month' : month}-';
    var total = 0;
    for (final entry in _dateEntryCounts.entries) {
      if (entry.key.startsWith(prefix)) total += entry.value;
    }
    return total;
  }
  
  JournalBook? get currentBook {
    if (_currentBookId == null) return null;
    try {
      return _books.firstWhere((book) => book.id == _currentBookId);
    } catch (e) {
      return null;
    }
  }
  
  Future<void> init({String? defaultBookName}) async {
    if (defaultBookName != null && defaultBookName.isNotEmpty) {
      _defaultBookName = defaultBookName;
    }
    _isLoading = true;
    notifyListeners();
    
    await _databaseService.init(defaultBookName: defaultBookName);
    await _loadBooks();
    _rebuildBookEntryCounts();
    
    if (_books.isNotEmpty) {
      await setCurrentBook(_books.first.id);
    }
    
    _isLoading = false;
    notifyListeners();
  }
  
  Future<void> _loadBooks() async {
    final booksBox = _databaseService.journalBooksBox;
    _books = booksBox.values.map((map) => JournalBook.fromMap(Map<String, dynamic>.from(map))).toList();
    _books.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }
  
  Future<void> setCurrentBook(String bookId, {bool forceReload = false}) async {
    if (!forceReload && _currentBookId == bookId) return;

    _currentBookId = bookId;
    await _loadEntriesForCurrentBook();
    notifyListeners();
  }

  Future<void> _reloadAllData() async {
    await _loadBooks();
    _rebuildBookEntryCounts();

    if (_books.isEmpty) {
      _currentBookId = null;
      _currentEntries = [];
      _rebuildEntryIndexes();
      return;
    }

    if (_currentBookId == null || !_books.any((book) => book.id == _currentBookId)) {
      _currentBookId = _books.first.id;
    }

    await _loadEntriesForCurrentBook();
  }
  
  Future<void> _loadEntriesForCurrentBook() async {
    if (_currentBookId == null) {
      _currentEntries = [];
      _rebuildEntryIndexes();
      return;
    }

    final bookId = _currentBookId!;
    final entriesBox = _databaseService.journalEntriesBox;
    _currentEntries = entriesBox.values
        .where((map) => Map<String, dynamic>.from(map)['bookId'] == bookId)
        .map((map) => JournalEntry.fromMap(Map<String, dynamic>.from(map)))
        .toList();

    _currentEntries.sort((a, b) {
      if (a.isPinned && !b.isPinned) return -1;
      if (!a.isPinned && b.isPinned) return 1;
      return b.createdAt.compareTo(a.createdAt);
    });
    _rebuildEntryIndexes();
  }

  void _rebuildEntryIndexes() {
    _entriesByDateKey.clear();
    _dateEntryCounts.clear();
    for (final entry in _currentEntries) {
      final key = entryDateKey(entry.createdAt);
      (_entriesByDateKey[key] ??= []).add(entry);
      _dateEntryCounts[key] = (_dateEntryCounts[key] ?? 0) + 1;
    }
    _entriesVersion++;
  }

  void _rebuildBookEntryCounts() {
    _entryCountByBook.clear();
    for (final map in _databaseService.journalEntriesBox.values) {
      final bookId = Map<String, dynamic>.from(map)['bookId'] as String;
      _entryCountByBook[bookId] = (_entryCountByBook[bookId] ?? 0) + 1;
    }
  }
  
  Future<void> createBook(String name) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final now = DateTime.now();
    
    final book = JournalBook(
      id: id,
      name: name,
      createdAt: now,
      updatedAt: now,
    );
    
    await _databaseService.journalBooksBox.put(id, book.toMap());
    await _loadBooks();
    
    if (_currentBookId == null) {
      await setCurrentBook(id);
    }
    
    notifyListeners();
  }
  
  Future<void> updateBook(String id, String name) async {
    final book = _books.firstWhere((b) => b.id == id);
    final updatedBook = book.copyWith(
      name: name,
      updatedAt: DateTime.now(),
    );
    
    await _databaseService.journalBooksBox.put(id, updatedBook.toMap());
    await _loadBooks();
    notifyListeners();
  }

  Future<void> reorderBooks(int oldIndex, int newIndex) async {
    if (oldIndex < newIndex) newIndex -= 1;
    final book = _books.removeAt(oldIndex);
    _books.insert(newIndex, book);
    // 保存排序顺序
    for (int i = 0; i < _books.length; i++) {
      final updated = _books[i].copyWith(sortOrder: i);
      await _databaseService.journalBooksBox.put(updated.id, updated.toMap());
    }
    notifyListeners();
  }
  
  Future<void> deleteBook(String id) async {
    final entriesBox = _databaseService.journalEntriesBox;
    final entriesToDelete = entriesBox.values
        .map((map) => JournalEntry.fromMap(Map<String, dynamic>.from(map)))
        .where((entry) => entry.bookId == id)
        .toList();
    
    await Future.wait([
      _databaseService.journalBooksBox.delete(id),
      ...entriesToDelete.map((entry) => entriesBox.delete(entry.id)),
    ]);

    _rebuildBookEntryCounts();
    await _loadBooks();
    
    if (_currentBookId == id) {
      if (_books.isNotEmpty) {
        await setCurrentBook(_books.first.id);
      } else {
        _currentBookId = null;
        _currentEntries = [];
      }
    }
    
    notifyListeners();
  }
  
  Future<String> createEntry(String content, {String title = '', List<String> tags = const [], int mood = 3, int importance = 0, String? fontFamily, double? fontSize, String? textColor, String? backgroundColor, String? backgroundImage, List<TodoItem>? todos, List<MediaAttachment>? media, List<String>? images, List<String>? recordings, DateTime? createdAt}) async {
    if (_currentBookId == null) return '';
    
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final now = DateTime.now();
    final entryCreatedAt = createdAt ?? now;
    
    final entry = JournalEntry(
      id: id,
      bookId: _currentBookId!,
      title: title,
      content: content,
      createdAt: entryCreatedAt,
      updatedAt: entryCreatedAt,
      tags: tags,
      mood: mood,
      importance: importance,
      fontFamily: fontFamily,
      fontSize: fontSize ?? 16.0,
      textColor: textColor,
      backgroundColor: backgroundColor,
      backgroundImage: backgroundImage,
      todos: todos ?? [],
      media: media ?? [],
      images: images ?? [],
      recordings: recordings ?? [],
    );
    
    await _databaseService.journalEntriesBox.put(id, entry.toMap());
    _rebuildBookEntryCounts();
    await _loadEntriesForCurrentBook();
    
    final bookIndex = _books.indexWhere((b) => b.id == _currentBookId);
    if (bookIndex != -1) {
      final book = _books[bookIndex];
      final updatedBook = book.copyWith(updatedAt: now);
      await _databaseService.journalBooksBox.put(book.id, updatedBook.toMap());
      await _loadBooks();
    }
    
    notifyListeners();
    return id;
  }
  
  Future<void> updateEntry(String id, String content, {String? title, bool? isPinned, List<String>? tags, int? mood, int? importance, String? fontFamily, double? fontSize, String? textColor, String? backgroundColor, String? backgroundImage, List<TodoItem>? todos, List<MediaAttachment>? media, List<String>? images, List<String>? recordings}) async {
    final entry = _currentEntries.firstWhere((e) => e.id == id);
    final updatedEntry = entry.copyWith(
      title: title,
      content: content,
      updatedAt: DateTime.now(),
      isPinned: isPinned,
      tags: tags,
      mood: mood,
      importance: importance,
      fontFamily: fontFamily,
      fontSize: fontSize,
      textColor: textColor,
      backgroundColor: backgroundColor,
      backgroundImage: backgroundImage,
      todos: todos,
      media: media,
      images: images,
      recordings: recordings,
    );
    
    await _databaseService.journalEntriesBox.put(id, updatedEntry.toMap());
    await _loadEntriesForCurrentBook();
    notifyListeners();
  }
  
  Future<void> deleteEntry(String id) async {
    await _databaseService.journalEntriesBox.delete(id);
    _rebuildBookEntryCounts();
    await _loadEntriesForCurrentBook();
    notifyListeners();
  }
  
  Future<void> togglePinEntry(String id) async {
    final entry = _currentEntries.firstWhere((e) => e.id == id);
    final updated = entry.copyWith(isPinned: !entry.isPinned, updatedAt: DateTime.now());
    await _databaseService.journalEntriesBox.put(id, updated.toMap());
    await _loadEntriesForCurrentBook();
    notifyListeners();
  }

  JournalEntry? getEntryById(String id) {
    try {
      return _currentEntries.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }
  
  int getEntryCountForBook(String bookId) => _entryCountByBook[bookId] ?? 0;
  
  List<JournalEntry> searchEntries(String query) {
    if (query.isEmpty) return _currentEntries;

    final trimmed = query.trim();
    if (trimmed.isEmpty) return _currentEntries;

    final allEntries = _databaseService.journalEntriesBox.values
        .map((map) => JournalEntry.fromMap(Map<String, dynamic>.from(map)))
        .where((entry) => ContentPreviewUtils.entryMatchesQuery(entry, trimmed))
        .toList();

    allEntries.sort((a, b) {
      if (a.isPinned && !b.isPinned) return -1;
      if (!a.isPinned && b.isPinned) return 1;
      return b.createdAt.compareTo(a.createdAt);
    });

    return allEntries;
  }
  
  Map<String, int> getStatistics() {
    final entriesBox = _databaseService.journalEntriesBox;
    final allEntries = entriesBox.values
        .map((map) => JournalEntry.fromMap(Map<String, dynamic>.from(map)))
        .toList();
    
    final totalEntries = allEntries.length;
    final totalBooks = _books.length;
    final pinnedEntries = allEntries.where((e) => e.isPinned).length;
    
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    final recentEntries = allEntries.where((e) => e.createdAt.isAfter(weekAgo)).length;
    
    final totalCharacters = allEntries.fold<int>(
      0,
      (sum, e) => sum + ContentPreviewUtils.stripAllMarkers(e.content).length,
    );
    
    return {
      'totalEntries': totalEntries,
      'totalBooks': totalBooks,
      'pinnedEntries': pinnedEntries,
      'recentEntries': recentEntries,
      'totalCharacters': totalCharacters,
    };
  }
  
  Future<String> exportToEncryptedJson(String password) async {
    final books = _books.map((b) => b.toMap()).toList();
    final entries = _databaseService.journalEntriesBox.values
        .map((map) => Map<String, dynamic>.from(map))
        .toList();

    final exportData = {
      'books': books,
      'entries': entries,
      'exportedAt': DateTime.now().toIso8601String(),
      'version': '3.0.0',
    };

    return ExportCryptoService.buildPasswordProtectedJson(
      exportData: exportData,
      password: password,
    );
  }

  Future<File> exportToEncryptedZip(String password) async {
    final books = _books.map((b) => b.toMap()).toList();
    final entries = _databaseService.journalEntriesBox.values
        .map((map) => Map<String, dynamic>.from(map))
        .toList();

    final localToArchive = BackupMediaService.rewriteEntriesForExport(entries);

    final exportData = {
      'books': books,
      'entries': entries,
      'exportedAt': DateTime.now().toIso8601String(),
      'version': '3.0.0',
    };

    final jsonString = ExportCryptoService.buildPasswordProtectedJson(
      exportData: exportData,
      password: password,
    );

    final jsonBytes = utf8.encode(jsonString);
    final archive = Archive();
    archive.addFile(ArchiveFile('flonote_export.json', jsonBytes.length, jsonBytes));
    await BackupMediaService.addMediaFilesToArchive(archive, localToArchive);

    final encoder = ZipEncoder();
    final zipData = encoder.encode(archive);
    if (zipData == null) {
      throw Exception('Failed to encode zip file');
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final fileName = 'flonote_export_$timestamp.zip';
    return BackupExportLocation.persistExport(Uint8List.fromList(zipData), fileName);
  }

  Future<String> getExportDirectory() async {
    return (await BackupExportLocation.resolveDirectory()).path;
  }

  Future<int?> peekBackupFormat(String filePath, {required bool isZip}) async {
    final jsonString = await _readBackupJson(filePath, isZip: isZip);
    if (jsonString == null) return null;
    return ExportCryptoService.peekFormat(jsonString);
  }

  Future<String?> _readBackupJson(String filePath, {required bool isZip}) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw Exception('File not found');
    }

    if (!isZip) {
      return file.readAsString();
    }

    final bytes = await file.readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes);
    for (final archiveFile in archive) {
      if (archiveFile.name == 'flonote_export.json') {
        return utf8.decode(archiveFile.content as List<int>);
      }
    }
    return null;
  }

  Future<int> importFromZip(String filePath, {String? password}) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw Exception('File not found');
    }

    final bytes = await file.readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes);

    String? jsonString;
    for (final archiveFile in archive) {
      if (archiveFile.name == 'flonote_export.json') {
        jsonString = utf8.decode(archiveFile.content as List<int>);
        break;
      }
    }

    if (jsonString == null) {
      throw Exception('Invalid backup file');
    }

    final archiveToLocal = await BackupMediaService.restoreMediaFromArchive(archive);
    return await _importFromJson(
      jsonString,
      password: password,
      archiveToLocal: archiveToLocal,
    );
  }

  Future<int> importFromJsonFile(String filePath, {String? password}) async {
    final jsonString = await _readBackupJson(filePath, isZip: false);
    if (jsonString == null) {
      throw Exception('Invalid backup file');
    }
    return await _importFromJson(jsonString, password: password);
  }

  Future<int> _importFromJson(
    String jsonString, {
    String? password,
    Map<String, String>? archiveToLocal,
  }) async {
    final outer = ExportCryptoService.parseOuterJson(jsonString);
    final format = outer['format'];
    final Map<String, dynamic> data;

    if (format == ExportCryptoService.formatVersionPassword) {
      if (password == null || password.isEmpty) {
        throw Exception('Backup password required');
      }
      final saltRaw = outer['salt'] as String?;
      if (saltRaw == null) {
        throw Exception('Invalid backup format');
      }
      final salt = base64Decode(saltRaw);
      final key = ExportCryptoService.deriveKeyFromPassword(password, salt);
      try {
        data = ExportCryptoService.decryptPayload(outer: outer, key: key);
      } catch (_) {
        throw Exception('Invalid backup password');
      }
    } else if (format == ExportCryptoService.formatVersionDevice && outer['encrypted'] is String) {
      final key = await _secureStorageService.getOrCreateEncryptionKey();
      try {
        data = ExportCryptoService.decryptPayload(outer: outer, key: key);
      } catch (_) {
        throw Exception('Invalid backup signature');
      }
    } else {
      final payload = outer['data'];
      if (payload == null) {
        throw Exception('Invalid backup format');
      }
      final payloadJson = jsonEncode(payload);
      final signature = outer['signature'] as String?;
      if (signature != null) {
        final key = await _secureStorageService.getOrCreateEncryptionKey();
        final valid = ExportCryptoService.verifyLegacySignature(payloadJson, signature) ||
            ExportCryptoService.verifySignature(payloadJson, signature, key);
        if (!valid) {
          throw Exception('Invalid backup signature');
        }
      }
      data = Map<String, dynamic>.from(payload as Map);
    }

    int importedCount = 0;

    await _databaseService.clearJournalData();

    final booksList = data['books'] as List<dynamic>?;
    if (booksList != null) {
      for (final bookMap in booksList) {
        final book = JournalBook.fromMap(Map<String, dynamic>.from(bookMap));
        await _databaseService.journalBooksBox.put(book.id, book.toMap());
      }
    }

    final entriesList = data['entries'] as List<dynamic>?;
    if (entriesList != null) {
      final entryMaps = entriesList
          .map((entryMap) => Map<String, dynamic>.from(entryMap as Map))
          .toList();
      if (archiveToLocal != null && archiveToLocal.isNotEmpty) {
        BackupMediaService.remapEntriesForImport(entryMaps, archiveToLocal);
      }
      for (final entryMap in entryMaps) {
        final entry = JournalEntry.fromMap(entryMap);
        await _databaseService.journalEntriesBox.put(entry.id, entry.toMap());
        importedCount++;
      }
    }

    await _databaseService.ensureDefaultBookExists();

    await _reloadAllData();
    notifyListeners();

    return importedCount;
  }
  
  Future<void> wipeAllData() async {
    await _databaseService.close();
    
    await _secureStorageService.deleteAllKeys();
    
    final appDir = await getApplicationDocumentsDirectory();
    final hiveFiles = [
      File('${appDir.path}/journal_books.hive'),
      File('${appDir.path}/journal_entries.hive'),
      File('${appDir.path}/journal_books.lock'),
      File('${appDir.path}/journal_entries.lock'),
    ];
    
    for (final file in hiveFiles) {
      if (await file.exists()) {
        await file.delete();
      }
    }
    
    _books = [];
    _currentBookId = null;
    _currentEntries = [];
    _entriesByDateKey.clear();
    _dateEntryCounts.clear();
    _entryCountByBook.clear();
    _entriesVersion = 0;
    
    await _databaseService.init(defaultBookName: _defaultBookName);
    await _loadBooks();
    _rebuildBookEntryCounts();
    
    if (_books.isNotEmpty) {
      await setCurrentBook(_books.first.id);
    }
    
    notifyListeners();
  }
}