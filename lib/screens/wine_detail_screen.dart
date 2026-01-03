import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../providers/wine_provider.dart';
import '../providers/language_provider.dart';
import '../models/wine.dart';
import '../widgets/wine_color_circle.dart';
import '../widgets/restzucker_chart.dart';
import '../widgets/app_logo.dart';
import 'new_wine_form_screen.dart';
import 'wine_descriptions_screen.dart';
import '../dialogs/add_description_dialog.dart';
import '../models/wine_description.dart';

class WineDetailScreen extends StatelessWidget {
  final String wineId;

  const WineDetailScreen({super.key, required this.wineId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final wineProvider = Provider.of<WineProvider>(context);
    final wine = wineProvider.getWineById(wineId);

    if (wine == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.wineDetail)),
        body: const Center(child: Text('Wein nicht gefunden')),
      );
    }

    // If wine is new (no summary), show form screen only if no descriptions exist
    // If descriptions exist, show descriptions screen instead
    if (wineProvider.isNewWine(wine) && 
        (wine.category == WineCategory.meineWeine || 
         wine.category == WineCategory.importierteBeschreibungen)) {
      if (wine.descriptions.isEmpty) {
        return NewWineFormScreen(wine: wine);
      } else {
        // Wine has descriptions but no summary, show descriptions screen
        return WineDescriptionsScreen(wineId: wine.id);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const AppLogo(height: 32),
            const SizedBox(width: 12),
            Expanded(child: Text(wine.displayName)),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Navigate back to the category list
            Navigator.of(context).popUntil((route) {
              return route.isFirst;
            });
          },
        ),
        actions: [
          IconButton(
            icon: Icon(wine.isFavorite ? Icons.favorite : Icons.favorite_border),
            color: wine.isFavorite ? Colors.red : null,
            onPressed: () {
              wineProvider.toggleFavorite(wineId);
            },
            tooltip: wine.isFavorite
                ? l10n.removeFromFavorites
                : l10n.addToFavorites,
          ),
          IconButton(
            icon: Image.asset(
              'assets/documents_icon.png',
              width: 24,
              height: 24,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.description, size: 24);
              },
            ),
            tooltip: 'Beschreibungen anzeigen',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => WineDescriptionsScreen(wineId: wine.id),
                ),
              );
            },
          ),
          Consumer<LanguageProvider>(
            builder: (context, languageProvider, _) {
              return PopupMenuButton<String>(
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
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Wine Image
            if (wine.imageUrl != null && wine.imageUrl!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _buildImage(wine.imageUrl!),
                ),
              ),
            
            // Producer and Region
            if (wine.producer.isNotEmpty)
              _buildInfoRow(context, l10n.producer, wine.producer),
            if (wine.producer.isNotEmpty && wine.region.isNotEmpty)
              const SizedBox(height: 8),
            if (wine.region.isNotEmpty)
              _buildInfoRow(context, l10n.region, wine.region),
            if (wine.year.isNotEmpty) ...[
              if (wine.producer.isNotEmpty || wine.region.isNotEmpty)
                const SizedBox(height: 8),
              _buildInfoRow(context, l10n.year, wine.year),
            ],
            
            if (wine.color.isNotEmpty) ...[
              const SizedBox(height: 24),
              
              // Color visualization
              Text(
                l10n.color,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                wine.color,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              // Color Circle Visualization with Restzucker Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  WineColorCircle(
                    colorHex: wine.colorHex,
                    colorDescription: wine.color,
                  ),
                  if (wine.restzucker != null) ...[
                    const SizedBox(width: 16),
                    RestzuckerChart(restzucker: wine.restzucker!, width: 20),
                  ],
                ],
              ),
            ],
            
            const SizedBox(height: 32),
            
            // Alcohol
            if (wine.alcohol > 0)
              _buildInfoRow(context, l10n.alcohol, '${wine.alcohol.toStringAsFixed(1)}%'),
            
            if (wine.saure != null) ...[
              if (wine.alcohol > 0) const SizedBox(height: 8),
              _buildInfoRow(context, l10n.saure, '${wine.saure!.toStringAsFixed(1)} ${l10n.saureUnit}'),
            ],
            
            if (wine.nose.isNotEmpty || wine.palate.isNotEmpty || wine.finish.isNotEmpty ||
                wine.vinification.isNotEmpty || wine.foodPairing.isNotEmpty)
              const SizedBox(height: 24),
            
            // Nose
            if (wine.nose.isNotEmpty)
              _buildSection(
                context,
                l10n.nose,
                wine.nose,
              ),
            
            // Palate
            if (wine.palate.isNotEmpty)
              _buildSection(
                context,
                l10n.palate,
                wine.palate,
              ),
            
            // Finish
            if (wine.finish.isNotEmpty)
              _buildSection(
                context,
                l10n.finish,
                wine.finish,
              ),
            
            // Vinification
            if (wine.vinification.isNotEmpty)
              _buildSection(
                context,
                l10n.vinification,
                wine.vinification,
              ),
            
            // Food Pairing
            if (wine.foodPairing.isNotEmpty)
              _buildSection(
                context,
                l10n.foodPairing,
                wine.foodPairing,
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final description = await showDialog<WineDescription>(
            context: context,
            builder: (context) => AddDescriptionDialog(
              defaultTitle: wine.displayName,
            ),
          );
          if (description != null) {
            final wineProvider = Provider.of<WineProvider>(context, listen: false);
            wineProvider.addDescription(wine.id, description);
          }
        },
        icon: const Icon(Icons.edit_note),
        label: Text(AppLocalizations.of(context)!.describeWine),
      ),
    );
  }

  Widget _buildImage(String imageUrl) {
    try {
      final imageData = imageUrl.split(',').last;
      return Image.memory(
        base64Decode(imageData),
        width: double.infinity,
        height: 300,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: 300,
            color: Colors.grey.shade200,
            child: const Icon(Icons.broken_image, size: 64),
          );
        },
      );
    } catch (e) {
      return Container(
        height: 300,
        color: Colors.grey.shade200,
        child: const Icon(Icons.broken_image, size: 64),
      );
    }
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }

  Widget _buildSection(BuildContext context, String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
