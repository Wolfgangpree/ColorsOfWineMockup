import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../providers/wine_provider.dart';
import '../models/wine_description.dart';
import '../models/wine.dart';
import '../widgets/app_logo.dart';
import 'wine_detail_screen.dart';
import '../dialogs/add_description_dialog.dart';
import '../models/wine_description.dart';

class WineDescriptionsScreen extends StatefulWidget {
  final String wineId;

  const WineDescriptionsScreen({
    super.key,
    required this.wineId,
  });

  @override
  State<WineDescriptionsScreen> createState() => _WineDescriptionsScreenState();
}

class _WineDescriptionsScreenState extends State<WineDescriptionsScreen> {
  @override
  void initState() {
    super.initState();
    // Enable all descriptions when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final wineProvider = Provider.of<WineProvider>(context, listen: false);
      wineProvider.enableAllDescriptionsForSummary(widget.wineId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final wineProvider = Provider.of<WineProvider>(context);
    final wine = wineProvider.getWineById(widget.wineId);

    if (wine == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.wineDetail)),
        body: const Center(child: Text('Wein nicht gefunden')),
      );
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
              icon: const Icon(Icons.info_outline),
              tooltip: l10n.showSummaryAndVisualization,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => WineDetailScreen(wineId: wine.id),
                  ),
                );
              },
            ),
          ],
        ),
      body: wine.descriptions.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l10n.noDescriptionsAvailable,
                      style: Theme.of(context).textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final description = await showDialog<WineDescription>(
                          context: context,
                          builder: (context) => AddDescriptionDialog(
                            defaultTitle: wine.displayName,
                          ),
                        );
                        if (description != null && mounted) {
                          wineProvider.addDescription(widget.wineId, description);
                        }
                      },
                      icon: const Icon(Icons.add),
                      label: Text(l10n.addDescription),
                    ),
                  ],
                ),
              ),
            )
          : ReorderableListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: wine.descriptions.length,
              onReorder: (oldIndex, newIndex) {
                wineProvider.reorderDescriptions(widget.wineId, oldIndex, newIndex);
              },
              itemBuilder: (context, index) {
                final description = wine.descriptions[index];
                return _DescriptionCard(
                  key: ValueKey(description.id),
                  wineId: widget.wineId,
                  description: description,
                  wineProvider: wineProvider,
                );
              },
            ),
      floatingActionButton: Align(
        alignment: Alignment.bottomRight,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            FloatingActionButton(
              heroTag: 'add_description',
              onPressed: () async {
                final description = await showDialog<WineDescription>(
                  context: context,
                  builder: (context) => AddDescriptionDialog(
                    defaultTitle: wine.displayName,
                  ),
                );
                if (description != null && mounted) {
                  wineProvider.addDescription(widget.wineId, description);
                }
              },
              child: const Icon(Icons.add),
              tooltip: l10n.addDescription,
            ),
            const SizedBox(height: 8),
            FloatingActionButton.extended(
              heroTag: 'generate_summary',
              onPressed: () {
                // For prototype: copy Chardonnay 2023 summary and visualization data to the current wine
                final wine = wineProvider.getWineById(widget.wineId);
                if (wine != null && wineProvider.isNewWine(wine)) {
                  // Find Chardonnay 2023 as template
                  final chardonnayTemplate = wineProvider.wines.firstWhere(
                    (w) => w.id == '1' && w.name == 'Chardonnay' && w.year == '2023',
                    orElse: () => wineProvider.wines.firstWhere((w) => w.id == '1'),
                  );
                  
                  // Update wine with Chardonnay template data
                  final updatedWine = wine.copyWith(
                    color: chardonnayTemplate.color,
                    nose: chardonnayTemplate.nose,
                    palate: chardonnayTemplate.palate,
                    finish: chardonnayTemplate.finish,
                    alcohol: chardonnayTemplate.alcohol,
                    restzucker: chardonnayTemplate.restzucker,
                    saure: chardonnayTemplate.saure,
                    vinification: chardonnayTemplate.vinification,
                    foodPairing: chardonnayTemplate.foodPairing,
                    colorHex: chardonnayTemplate.colorHex,
                  );
                  
                  wineProvider.updateWine(updatedWine);
                }
                
                // Navigate to wine detail screen with summary
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => WineDetailScreen(wineId: widget.wineId),
                  ),
                );
              },
              icon: const Icon(Icons.auto_awesome),
              label: Text(l10n.generateSummaryAndVisualization),
            ),
          ],
        ),
      ),
    );
  }
}

class _DescriptionCard extends StatefulWidget {
  final String wineId;
  final WineDescription description;
  final WineProvider wineProvider;

  const _DescriptionCard({
    super.key,
    required this.wineId,
    required this.description,
    required this.wineProvider,
  });

  @override
  State<_DescriptionCard> createState() => _DescriptionCardState();
}

class _DescriptionCardState extends State<_DescriptionCard> {
  bool _isEditing = false;
  late TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.description.text);
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  bool get _isExpanded => widget.description.isExpanded;

  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Konnte URL nicht öffnen: $url')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              // Toggle expand when clicking on the tile (but not on checkbox)
              final newExpandedState = !_isExpanded;
              widget.wineProvider.toggleDescriptionExpanded(
                widget.wineId,
                widget.description.id,
                newExpandedState,
              );
              if (!newExpandedState) {
                setState(() {
                  _isEditing = false;
                });
              }
            },
            child: ListTile(
              leading: GestureDetector(
                onTap: () {
                  // Handle checkbox click separately
                  widget.wineProvider.toggleDescriptionForSummary(
                    widget.wineId,
                    widget.description.id,
                    !widget.description.isUsedForSummary,
                  );
                },
                child: Checkbox(
                  value: widget.description.isUsedForSummary,
                  onChanged: (bool? value) {
                    widget.wineProvider.toggleDescriptionForSummary(
                      widget.wineId,
                      widget.description.id,
                      value ?? false,
                    );
                  },
                ),
              ),
              title: Text(
                widget.description.source,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: widget.description.url != null && widget.description.url!.isNotEmpty
                  ? GestureDetector(
                      onTap: () {
                        _launchURL(widget.description.url!);
                      },
                      child: Text(
                        widget.description.url!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          decoration: TextDecoration.underline,
                          fontSize: 12,
                        ),
                      ),
                    )
                  : null,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    color: Colors.red,
                    tooltip: l10n.deleteDescription,
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text(l10n.deleteDescription),
                          content: Text(l10n.deleteDescriptionConfirm),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: Text(l10n.cancel),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                widget.wineProvider.removeDescription(
                                  widget.wineId,
                                  widget.description.id,
                                );
                                Navigator.of(context).pop();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                              ),
                              child: Text(l10n.delete),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  Icon(_isExpanded ? Icons.expand_less : Icons.expand_more),
                ],
              ),
            ),
          ),
          if (_isExpanded)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: _isEditing
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _textController,
                          maxLines: null,
                          minLines: 5,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(),
                            hintText: 'Beschreibungstext eingeben...',
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _isEditing = false;
                                  _textController.text = widget.description.text;
                                });
                              },
                              child: Text(l10n.cancel),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: () {
                                widget.wineProvider.updateDescriptionText(
                                  widget.wineId,
                                  widget.description.id,
                                  _textController.text,
                                );
                                setState(() {
                                  _isEditing = false;
                                });
                              },
                              child: Text(l10n.save),
                            ),
                          ],
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.description.text.isEmpty
                              ? '(Kein Text vorhanden)'
                              : widget.description.text,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () {
                              setState(() {
                                _isEditing = true;
                                _textController.text = widget.description.text;
                              });
                            },
                            icon: const Icon(Icons.edit, size: 16),
                            label: Text(l10n.edit),
                          ),
                        ),
                      ],
                    ),
            ),
        ],
      ),
    );
  }
}
