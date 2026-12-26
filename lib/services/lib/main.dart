import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/xtream_account.dart';
import 'services/xtream_api.dart';
import 'theme/app_theme.dart';
import 'screens/main_layout.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HeshamTvApp());
}

class HeshamTvApp extends StatefulWidget {
  const HeshamTvApp({super.key});
  @override
  State<HeshamTvApp> createState() => _HeshamTvAppState();
}

class _HeshamTvAppState extends State<HeshamTvApp> {
  bool isLightTheme = false;
  List<XtreamAccount> accounts = [];
  int activeIndex = 0;
  Set<String> favorites = {};

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    isLightTheme = prefs.getBool('isLightTheme') ?? false;
    favorites = (prefs.getStringList('favorites') ?? []).toSet();
    final raw = prefs.getStringList('accounts') ?? [];
    accounts = raw.map((e) => XtreamAccount.fromJson(jsonDecode(e))).toList();
    activeIndex = (prefs.getInt('activeIndex') ?? 0).clamp(0, accounts.isEmpty ? 0 : accounts.length - 1);
    setState(() {});
    for (final acc in accounts) {
      await XtreamApi.refreshAccountInfo(acc);
    }
    setState(() {});
  }

  Future<void> savePrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLightTheme', isLightTheme);
    await prefs.setStringList('favorites', favorites.toList());
    await prefs.setStringList('accounts', accounts.map((e) => jsonEncode(e.toJson())).toList());
    await prefs.setInt('activeIndex', activeIndex);
  }

  void toggleTheme() {
    setState(() => isLightTheme = !isLightTheme);
    savePrefs();
  }

  void selectAccount(int index) {
    setState(() => activeIndex = index);
    savePrefs();
  }

  void addAccount(XtreamAccount acc) async {
    await XtreamApi.refreshAccountInfo(acc);
    setState(() {
      accounts.add(acc);
      activeIndex = accounts.length - 1;
    });
    savePrefs();
  }

  void toggleFavorite(String key) {
    setState(() {
      if (favorites.contains(key)) {
        favorites.remove(key);
      } else {
        favorites.add(key);
      }
    });
    savePrefs();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hesham TV 4K',
      debugShowCheckedModeBanner: false,
      theme: isLightTheme ? AppTheme.lightTheme : AppTheme.darkTheme,
      builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
      home: MainLayout(
        isLightTheme: isLightTheme,
        onToggleTheme: toggleTheme,
        accounts: accounts,
        activeIndex: activeIndex,
        onSelectAccount: selectAccount,
        onAddAccount: addAccount,
        favorites: favorites,
        onToggleFavorite: toggleFavorite,
      ),
    );
  }
}
