import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'providers/journal_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/theme_provider.dart';
import 'services/secure_storage_service.dart';
import 'services/hive_database_service.dart';
import 'screens/home_screen.dart';
import 'l10n/app_localizations.dart';
import 'utils/app_messenger.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final secureStorageService = SecureStorageService();
  final hiveDatabaseService = HiveDatabaseService(secureStorageService);
  final journalProvider = JournalProvider(hiveDatabaseService, secureStorageService);
  final localeProvider = LocaleProvider();
  final themeProvider = ThemeProvider();
  
  await localeProvider.init();
  final defaultBookName = AppLocalizations(localeProvider.locale).defaultBookName;
  await Future.wait([
    journalProvider.init(defaultBookName: defaultBookName),
    themeProvider.init(),
  ]);
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: journalProvider),
        ChangeNotifierProvider.value(value: localeProvider),
        ChangeNotifierProvider.value(value: themeProvider),
      ],
      child: const FloNoteApp(),
    ),
  );
}

class FloNoteApp extends StatelessWidget {
  const FloNoteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<LocaleProvider, ThemeProvider>(
      builder: (context, localeProvider, themeProvider, child) {
        return MaterialApp(
          scaffoldMessengerKey: rootScaffoldMessengerKey,
          title: '${AppLocalizations(localeProvider.locale).appTitle} FloNote',
          debugShowCheckedModeBanner: false,
          theme: themeProvider.theme,
          locale: localeProvider.locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('zh'),
            Locale('en'),
            Locale('ru'),
          ],
          localeResolutionCallback: (locale, supported) {
            if (locale == null) return supported.first;
            for (final supportedLocale in supported) {
              if (supportedLocale.languageCode == locale.languageCode) {
                return supportedLocale;
              }
            }
            if (locale.languageCode.startsWith('zh')) return const Locale('zh');
            if (locale.languageCode.startsWith('ru')) return const Locale('ru');
            return const Locale('en');
          },
          home: const HomeScreen(),
        );
      },
    );
  }
}