import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../models/wine.dart';
import '../dialogs/add_description_dialog.dart';
import '../models/wine_description.dart';

class AddWineDialog extends StatefulWidget {
  final WineCategory category;

  const AddWineDialog({
    super.key,
    required this.category,
  });

  @override
  State<AddWineDialog> createState() => _AddWineDialogState();
}

class _AddWineDialogState extends State<AddWineDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _yearController;
  late TextEditingController _producerController;
  late TextEditingController _regionController;
  late TextEditingController _countryController;
  
  String? _imageBase64;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _yearController = TextEditingController();
    _producerController = TextEditingController();
    _regionController = TextEditingController();
    _countryController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _yearController.dispose();
    _producerController.dispose();
    _regionController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );

    if (result != null && result.files.single.bytes != null) {
      final bytes = result.files.single.bytes!;
      final base64String = base64Encode(bytes);
      setState(() {
        _imageBase64 = 'data:image/${result.files.single.extension};base64,$base64String';
      });
    }
  }

  void _removeImage() {
    setState(() {
      _imageBase64 = null;
    });
  }

  bool _hasAtLeastOneField() {
    return _nameController.text.trim().isNotEmpty ||
        _yearController.text.trim().isNotEmpty ||
        _producerController.text.trim().isNotEmpty ||
        _regionController.text.trim().isNotEmpty ||
        _countryController.text.trim().isNotEmpty ||
        _imageBase64 != null;
  }

  void _saveWine() {
    if (!_hasAtLeastOneField()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.atLeastOneFieldRequired),
        ),
      );
      return;
    }

    final wine = Wine(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim().isEmpty ? 'Unbenannt' : _nameController.text.trim(),
      year: _yearController.text.trim().isEmpty ? '' : _yearController.text.trim(),
      producer: _producerController.text.trim().isEmpty ? '' : _producerController.text.trim(),
      region: _regionController.text.trim().isEmpty ? '' : _regionController.text.trim(),
      category: widget.category,
      color: '',
      nose: '',
      palate: '',
      finish: '',
      alcohol: 0.0,
      restzucker: null,
      saure: null,
      vinification: '',
      foodPairing: '',
      colorHex: null,
      country: _countryController.text.trim().isEmpty ? '' : _countryController.text.trim(),
      imageUrl: _imageBase64,
    );

    Navigator.of(context).pop(wine);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isImport = widget.category == WineCategory.importierteBeschreibungen;

    return AlertDialog(
      title: Text(isImport ? l10n.importWine : l10n.addWine),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Photo section
                if (_imageBase64 != null)
                  Stack(
                    children: [
                      Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.memory(
                            base64Decode(_imageBase64!.split(',').last),
                            height: 200,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black54,
                          ),
                          onPressed: _removeImage,
                          tooltip: l10n.removePhoto,
                        ),
                      ),
                    ],
                  )
                else
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    width: double.infinity,
                    height: 200,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: OutlinedButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.add_photo_alternate),
                      label: Text(l10n.addPhoto),
                    ),
                  ),
                
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(labelText: l10n.name),
                  textCapitalization: TextCapitalization.words,
                ),
                TextFormField(
                  controller: _yearController,
                  decoration: InputDecoration(labelText: l10n.year),
                ),
                TextFormField(
                  controller: _producerController,
                  decoration: InputDecoration(labelText: l10n.producer),
                  textCapitalization: TextCapitalization.words,
                ),
                TextFormField(
                  controller: _regionController,
                  decoration: InputDecoration(labelText: l10n.region),
                  textCapitalization: TextCapitalization.words,
                ),
                TextFormField(
                  controller: _countryController,
                  decoration: InputDecoration(labelText: l10n.country),
                  textCapitalization: TextCapitalization.words,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        ElevatedButton.icon(
          onPressed: () async {
            if (!_hasAtLeastOneField()) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.atLeastOneFieldRequired),
                ),
              );
              return;
            }
            // Save wine first, then show description dialog
            final name = _nameController.text.trim().isEmpty ? 'Unbenannt' : _nameController.text.trim();
            final year = _yearController.text.trim();
            final defaultTitle = year.isNotEmpty ? '$name $year' : name;
            final description = await showDialog<WineDescription>(
              context: context,
              builder: (context) => AddDescriptionDialog(
                defaultTitle: defaultTitle,
              ),
            );
            if (description != null) {
              // Save wine with description
              final wine = Wine(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                name: name,
                year: year,
                producer: _producerController.text.trim().isEmpty ? '' : _producerController.text.trim(),
                region: _regionController.text.trim().isEmpty ? '' : _regionController.text.trim(),
                category: widget.category,
                color: '',
                nose: '',
                palate: '',
                finish: '',
                alcohol: 0.0,
                restzucker: null,
                saure: null,
                vinification: '',
                foodPairing: '',
                colorHex: null,
                country: _countryController.text.trim().isEmpty ? '' : _countryController.text.trim(),
                imageUrl: _imageBase64,
                descriptions: [description],
              );
              Navigator.of(context).pop(wine);
            }
          },
          icon: const Icon(Icons.edit_note),
          label: Text(l10n.describeWine),
        ),
        ElevatedButton.icon(
          onPressed: _saveWine,
          icon: const Icon(Icons.search),
          label: Text(l10n.searchWineDescriptions),
        ),
      ],
    );
  }
}
