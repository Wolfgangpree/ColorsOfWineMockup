import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../models/wine.dart';
import '../providers/wine_provider.dart';
import '../dialogs/add_wine_dialog.dart';
import 'wine_detail_screen.dart';
import 'wine_descriptions_screen.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class WineListScreen extends StatefulWidget {
  final String title;
  final WineCategory category;
  final List<Wine> wines;

  const WineListScreen({
    super.key,
    required this.title,
    required this.category,
    required this.wines,
  });

  @override
  State<WineListScreen> createState() => _WineListScreenState();
}

class _WineListScreenState extends State<WineListScreen> {
  String _sortBy = 'none'; // 'none', 'name', 'year'

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final wineProvider = Provider.of<WineProvider>(context);
    
    // Get sorted wines
    List<Wine> displayWines = List.from(widget.wines);
    if (_sortBy == 'name') {
      displayWines.sort((a, b) => a.displayName.compareTo(b.displayName));
    } else if (_sortBy == 'year') {
      displayWines.sort((a, b) {
        final yearA = int.tryParse(a.year) ?? 0;
        final yearB = int.tryParse(b.year) ?? 0;
        return yearB.compareTo(yearA); // Descending (newest first)
      });
    }

    Widget body;
    if (displayWines.isEmpty) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.wine_bar_outlined,
                size: 64,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.noWinesInCategory,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    } else {
      body = ReorderableListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: displayWines.length,
        onReorder: (oldIndex, newIndex) {
          final wineIds = displayWines.map((w) => w.id).toList();
          wineProvider.reorderWinesInCategory(widget.category, wineIds, oldIndex, newIndex);
        },
        itemBuilder: (context, index) {
          final wine = displayWines[index];
          return Card(
            key: ValueKey(wine.id),
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: ListTile(
              leading: _buildLeading(context, wine),
              title: Text(
                wine.displayName,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(wine.producer.isNotEmpty ? wine.producer : '-'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(
                      wine.isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: wine.isFavorite ? Colors.red : null,
                    ),
                    onPressed: () {
                      wineProvider.toggleFavorite(wine.id);
                    },
                    tooltip: wine.isFavorite
                        ? l10n.removeFromFavorites
                        : l10n.addToFavorites,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    color: Colors.red,
                    onPressed: () => _showDeleteConfirmation(context, wine, wineProvider, l10n),
                    tooltip: l10n.deleteWine,
                  ),
                ],
              ),
              onTap: () {
                // For importierte Beschreibungen and meine Weine, show detail screen
                // For favoriten, show detail screen
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => WineDetailScreen(wineId: wine.id),
                  ),
                );
              },
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            onSelected: (value) {
              setState(() {
                _sortBy = value;
              });
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'none',
                child: Text('Keine Sortierung'),
              ),
              const PopupMenuItem<String>(
                value: 'name',
                child: Text('Nach Namen'),
              ),
              const PopupMenuItem<String>(
                value: 'year',
                child: Text('Nach Jahrgang'),
              ),
            ],
          ),
        ],
      ),
      body: body,
      floatingActionButton: (widget.category == WineCategory.meineWeine ||
              widget.category == WineCategory.importierteBeschreibungen)
          ? FloatingActionButton(
              heroTag: 'fab_${widget.category.name}',
              onPressed: () async {
                if (widget.category == WineCategory.importierteBeschreibungen) {
                  // JSON import for importierte Beschreibungen
                  final result = await FilePicker.platform.pickFiles(
                    type: FileType.custom,
                    allowedExtensions: ['json'],
                    withData: true,
                  );
                  
                  if (result != null && result.files.single.bytes != null) {
                    try {
                      final jsonString = utf8.decode(result.files.single.bytes!);
                      final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;
                      final wine = Wine.fromJson(jsonData);
                      // Ensure category is correct
                      final importedWine = wine.copyWith(
                        category: WineCategory.importierteBeschreibungen,
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                      );
                      wineProvider.addWine(importedWine);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Wein erfolgreich importiert: ${wine.displayName}')),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Fehler beim Importieren: $e')),
                      );
                    }
                  }
                } else {
                  // Normal form dialog for meine Weine
                  final result = await showDialog<Wine>(
                    context: context,
                    builder: (context) => AddWineDialog(category: widget.category),
                  );
                  if (result != null) {
                    wineProvider.addWine(result);
                    // Navigate to Chardonnay descriptions screen (prototype)
                    final chardonnayWine = wineProvider.wines.firstWhere(
                      (w) => w.id == '1' && w.name == 'Chardonnay' && w.year == '2023',
                      orElse: () => wineProvider.wines.firstWhere((w) => w.id == '1'),
                    );
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => WineDescriptionsScreen(wineId: chardonnayWine.id),
                      ),
                    );
                  }
                }
              },
              tooltip: widget.category == WineCategory.meineWeine
                  ? l10n.addWine
                  : l10n.importWine,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildLeading(BuildContext context, Wine wine) {
    if (wine.imageUrl != null && wine.imageUrl!.isNotEmpty) {
      try {
        final imageData = wine.imageUrl!.split(',').last;
        return ClipOval(
          child: Image.memory(
            base64Decode(imageData),
            width: 48,
            height: 48,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return _buildDefaultAvatar(context, wine);
            },
          ),
        );
      } catch (e) {
        return _buildDefaultAvatar(context, wine);
      }
    }
    return _buildDefaultAvatar(context, wine);
  }

  Widget _buildDefaultAvatar(BuildContext context, Wine wine) {
    Color? backgroundColor;
    if (wine.colorHex != null && wine.colorHex!.isNotEmpty) {
      backgroundColor = _getColorFromHex(wine.colorHex);
    }
    
    return CircleAvatar(
      backgroundColor: backgroundColor ?? Theme.of(context).colorScheme.primary,
      radius: 24,
      child: wine.name.isNotEmpty
          ? Text(
              wine.name[0].toUpperCase(),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            )
          : const Icon(Icons.wine_bar, color: Colors.white),
    );
  }

  Color? _getColorFromHex(String? hexString) {
    if (hexString == null || hexString.isEmpty) return null;
    final hexCode = hexString.replaceAll('#', '');
    try {
      return Color(int.parse('FF$hexCode', radix: 16));
    } catch (e) {
      return null;
    }
  }

  void _showDeleteConfirmation(BuildContext context, Wine wine, WineProvider wineProvider, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.deleteWine),
          content: Text(l10n.deleteWineConfirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () {
                wineProvider.removeWine(wine.id);
                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${wine.displayName} wurde gelöscht')),
                );
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: Text(l10n.delete),
            ),
          ],
        );
      },
    );
  }
}
