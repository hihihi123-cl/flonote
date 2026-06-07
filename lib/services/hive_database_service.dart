import 'dart:io';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'secure_storage_service.dart';

class HiveDatabaseService {
  static const String _journalBooksBoxName = 'journal_books';
  static const String _journalEntriesBoxName = 'journal_entries';
  static const String fallbackDefaultBookName = '墨染流年';

  final SecureStorageService _secureStorageService;
  late Box<Map> _journalBooksBox;
  late Box<Map> _journalEntriesBox;
  String _defaultBookName = fallbackDefaultBookName;
  
  HiveDatabaseService(this._secureStorageService);
  
  Future<void> init({String? defaultBookName}) async {
    if (defaultBookName != null && defaultBookName.isNotEmpty) {
      _defaultBookName = defaultBookName;
    }
    await Hive.initFlutter();
    
    try {
      final encryptionKey = await _secureStorageService.getOrCreateEncryptionKey();
      
      final encryptionCipher = HiveAesCipher(encryptionKey);
      
      _journalBooksBox = await Hive.openBox<Map>(
        _journalBooksBoxName,
        encryptionCipher: encryptionCipher,
      );
      
      _journalEntriesBox = await Hive.openBox<Map>(
        _journalEntriesBoxName,
        encryptionCipher: encryptionCipher,
      );
      
      if (_journalBooksBox.isEmpty) {
        await _createDefaultBook();
      }
    } catch (e) {
      if (e is HiveError) {
        await _handleCorruptedDatabase();
      } else {
        rethrow;
      }
    }
  }
  
  Future<void> _handleCorruptedDatabase() async {
    final appDir = await getApplicationDocumentsDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    
    final corruptedBooksFile = File('${appDir.path}/$_journalBooksBoxName.hive');
    final corruptedEntriesFile = File('${appDir.path}/$_journalEntriesBoxName.hive');
    
    if (await corruptedBooksFile.exists()) {
      await corruptedBooksFile.rename('${appDir.path}/$_journalBooksBoxName.corrupted.$timestamp');
    }
    
    if (await corruptedEntriesFile.exists()) {
      await corruptedEntriesFile.rename('${appDir.path}/$_journalEntriesBoxName.corrupted.$timestamp');
    }
    
    final booksLockFile = File('${appDir.path}/$_journalBooksBoxName.lock');
    final entriesLockFile = File('${appDir.path}/$_journalEntriesBoxName.lock');
    
    if (await booksLockFile.exists()) {
      await booksLockFile.delete();
    }
    
    if (await entriesLockFile.exists()) {
      await entriesLockFile.delete();
    }
    
    await Hive.close();
    await Hive.initFlutter();
    
    final encryptionKey = await _secureStorageService.getOrCreateEncryptionKey();
    
    final encryptionCipher = HiveAesCipher(encryptionKey);
    
    _journalBooksBox = await Hive.openBox<Map>(
      _journalBooksBoxName,
      encryptionCipher: encryptionCipher,
    );
    
    _journalEntriesBox = await Hive.openBox<Map>(
      _journalEntriesBoxName,
      encryptionCipher: encryptionCipher,
    );
    
    await _createDefaultBook();
  }
  
  Future<void> _createDefaultBook() async {
    final defaultBook = {
      'id': 'default_book',
      'name': _defaultBookName,
      'createdAt': DateTime.now().toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
    };

    await _journalBooksBox.put('default_book', defaultBook);
  }

  Future<void> clearJournalData() async {
    await _journalEntriesBox.clear();
    await _journalBooksBox.clear();
  }

  Future<void> ensureDefaultBookExists() async {
    if (_journalBooksBox.isEmpty) {
      await _createDefaultBook();
    }
  }
  
  Box<Map> get journalBooksBox => _journalBooksBox;
  Box<Map> get journalEntriesBox => _journalEntriesBox;
  
  Future<void> close() async {
    await _journalBooksBox.close();
    await _journalEntriesBox.close();
    await Hive.close();
  }
}