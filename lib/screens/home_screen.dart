import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../models/wine.dart';
import '../providers/wine_provider.dart';
import '../providers/language_provider.dart';
import '../widgets/app_logo.dart';
import 'wine_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final wineProvider = Provider.of<WineProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);

    final List<CategoryTab> categories = [
      CategoryTab(
        title: l10n.meineWeine,
        icon: Icons.wine_bar,
        category: WineCategory.meineWeine,
        wines: wineProvider.meineWeine,
      ),
      CategoryTab(
        title: l10n.importierteBeschreibungen,
        icon: Icons.import_export,
        category: WineCategory.importierteBeschreibungen,
        wines: wineProvider.importierteBeschreibungen,
      ),
      CategoryTab(
        title: l10n.favoriten,
        icon: Icons.favorite,
        category: WineCategory.favoriten,
        wines: wineProvider.favoriten,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const AppLogo(height: 32),
            const SizedBox(width: 12),
            Expanded(child: Text(l10n.appTitle)),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.language),
            onSelected: (String value) {
              final newLocale = value == 'de' 
                  ? const Locale('de', '') 
                  : const Locale('en', '');
              languageProvider.setLanguage(newLocale);
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'de',
                child: Row(
                  children: [
                    if (languageProvider.locale.languageCode == 'de')
                      const Icon(Icons.check, size: 20),
                    if (languageProvider.locale.languageCode == 'de')
                      const SizedBox(width: 8),
                    const Text('Deutsch'),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'en',
                child: Row(
                  children: [
                    if (languageProvider.locale.languageCode == 'en')
                      const Icon(Icons.check, size: 20),
                    if (languageProvider.locale.languageCode == 'en')
                      const SizedBox(width: 8),
                    const Text('English'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: categories
            .map((cat) => WineListScreen(
                  title: cat.title,
                  category: cat.category,
                  wines: cat.wines,
                ))
            .toList(),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: categories
            .map((cat) => BottomNavigationBarItem(
                  icon: Icon(cat.icon),
                  label: cat.title,
                ))
            .toList(),
      ),
    );
  }
}

class CategoryTab {
  final String title;
  final IconData icon;
  final WineCategory category;
  final List<Wine> wines;

  CategoryTab({
    required this.title,
    required this.icon,
    required this.category,
    required this.wines,
  });
}
