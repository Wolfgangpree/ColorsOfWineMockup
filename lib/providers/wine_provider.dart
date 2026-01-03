import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/wine.dart';
import '../models/wine_description.dart';
import '../data/sample_wines.dart';

class WineProvider extends ChangeNotifier {
  List<Wine> _wines = [];
  Map<String, int> _wineOrder = {}; // Maps wine ID to order index
  Set<String> _initializedWines = {}; // Track which wines have been initialized
  static const String _winesKey = 'wines_state';
  
  List<Wine> get wines => _wines;
  
  List<Wine> _getOrderedWines(List<Wine> wines) {
    final ordered = List<Wine>.from(wines);
    ordered.sort((a, b) {
      final orderA = _wineOrder[a.id] ?? 999999;
      final orderB = _wineOrder[b.id] ?? 999999;
      return orderA.compareTo(orderB);
    });
    return ordered;
  }
  
  List<Wine> get meineWeine => 
      _getOrderedWines(_wines.where((w) => w.category == WineCategory.meineWeine).toList());
  
  List<Wine> get importierteBeschreibungen => 
      _getOrderedWines(_wines.where((w) => w.category == WineCategory.importierteBeschreibungen).toList());
  
  List<Wine> get favoriten => 
      _getOrderedWines(_wines.where((w) => w.isFavorite).toList());

  Future<void> loadInitialData() async {
    _wines = List.from(sampleWines);
    _initializedWines.clear();
    
    // Initialize order for all wines
    for (int i = 0; i < _wines.length; i++) {
      _wineOrder[_wines[i].id] = i;
    }
    
    // Load saved states from SharedPreferences
    await _loadStates();
    
    // Mark wines with saved states (non-default checkbox states) as initialized
    for (var wine in _wines) {
      // If any description has isUsedForSummary=false or isExpanded=true, 
      // it means the user has interacted with it, so mark as initialized
      if (wine.descriptions.any((desc) => !desc.isUsedForSummary || desc.isExpanded)) {
        _initializedWines.add(wine.id);
      }
    }
    
    notifyListeners();
  }

  Future<void> _loadStates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedWinesJson = prefs.getString(_winesKey);
      if (savedWinesJson != null) {
        final savedWinesList = jsonDecode(savedWinesJson) as List<dynamic>;
        final savedWines = savedWinesList
            .map((w) => Wine.fromJson(w as Map<String, dynamic>))
            .toList();
        
        // Merge saved states with current wines
        for (var savedWine in savedWines) {
          final index = _wines.indexWhere((w) => w.id == savedWine.id);
          if (index != -1) {
            // Update descriptions with saved states
            final currentWine = _wines[index];
            final savedDescriptions = savedWine.descriptions;
            
            // Create a map of saved descriptions by id
            final savedDescMap = {
              for (var desc in savedDescriptions) desc.id: desc
            };
            
            // Update current descriptions with saved states
            final updatedDescriptions = currentWine.descriptions.map((desc) {
              final savedDesc = savedDescMap[desc.id];
              if (savedDesc != null) {
                return desc.copyWith(
                  isUsedForSummary: savedDesc.isUsedForSummary,
                  isExpanded: savedDesc.isExpanded,
                  text: savedDesc.text, // Also restore edited text
                );
              }
              return desc;
            }).toList();
            
            _wines[index] = currentWine.copyWith(
              descriptions: updatedDescriptions,
              isFavorite: savedWine.isFavorite,
            );
          }
        }
      }
    } catch (e) {
      // If loading fails, continue with default data
      debugPrint('Error loading saved states: $e');
    }
  }

  Future<void> _saveStates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final winesJson = jsonEncode(_wines.map((w) => w.toJson()).toList());
      await prefs.setString(_winesKey, winesJson);
    } catch (e) {
      debugPrint('Error saving states: $e');
    }
  }

  void addWine(Wine wine) {
    _wines.add(wine);
    // Set initial order
    final categoryWines = _wines.where((w) => w.category == wine.category).toList();
    _wineOrder[wine.id] = categoryWines.length - 1;
    _saveStates();
    notifyListeners();
  }

  void removeWine(String id) {
    _wines.removeWhere((w) => w.id == id);
    _wineOrder.remove(id);
    _saveStates();
    notifyListeners();
  }

  void toggleFavorite(String id) {
    final index = _wines.indexWhere((w) => w.id == id);
    if (index != -1) {
      _wines[index] = _wines[index].copyWith(isFavorite: !_wines[index].isFavorite);
      _saveStates();
      notifyListeners();
    }
  }

  void updateWine(Wine wine) {
    final index = _wines.indexWhere((w) => w.id == wine.id);
    if (index != -1) {
      _wines[index] = wine;
      _saveStates();
      notifyListeners();
    }
  }

  Wine? getWineById(String id) {
    try {
      return _wines.firstWhere((w) => w.id == id);
    } catch (e) {
      return null;
    }
  }

  void toggleDescriptionForSummary(String wineId, String descriptionId, bool value) {
    final wineIndex = _wines.indexWhere((w) => w.id == wineId);
    if (wineIndex != -1) {
      final wine = _wines[wineIndex];
      final updatedDescriptions = wine.descriptions.map((desc) {
        if (desc.id == descriptionId) {
          return desc.copyWith(isUsedForSummary: value);
        }
        return desc;
      }).toList();
      
      _wines[wineIndex] = wine.copyWith(descriptions: updatedDescriptions);
      _saveStates();
      notifyListeners();
    }
  }

  void updateDescriptionText(String wineId, String descriptionId, String text) {
    final wineIndex = _wines.indexWhere((w) => w.id == wineId);
    if (wineIndex != -1) {
      final wine = _wines[wineIndex];
      final updatedDescriptions = wine.descriptions.map((desc) {
        if (desc.id == descriptionId) {
          return desc.copyWith(text: text);
        }
        return desc;
      }).toList();

      _wines[wineIndex] = wine.copyWith(descriptions: updatedDescriptions);
      _saveStates();
      notifyListeners();
    }
  }

  void toggleDescriptionExpanded(String wineId, String descriptionId, bool value) {
    final wineIndex = _wines.indexWhere((w) => w.id == wineId);
    if (wineIndex != -1) {
      final wine = _wines[wineIndex];
      final updatedDescriptions = wine.descriptions.map((desc) {
        if (desc.id == descriptionId) {
          return desc.copyWith(isExpanded: value);
        }
        return desc;
      }).toList();

      _wines[wineIndex] = wine.copyWith(descriptions: updatedDescriptions);
      _saveStates();
      notifyListeners();
    }
  }

  void enableAllDescriptionsForSummary(String wineId) {
    // Only initialize if not already done (to preserve saved checkbox states)
    if (_initializedWines.contains(wineId)) {
      return;
    }
    
    final wineIndex = _wines.indexWhere((w) => w.id == wineId);
    if (wineIndex != -1) {
      final wine = _wines[wineIndex];
      
      // Always set all to true on first open
      final updatedDescriptions = wine.descriptions.map((desc) {
        return desc.copyWith(isUsedForSummary: true);
      }).toList();
      
      _wines[wineIndex] = wine.copyWith(descriptions: updatedDescriptions);
      _saveStates();
      _initializedWines.add(wineId);
      notifyListeners();
    }
  }

  void reorderWinesInCategory(WineCategory category, List<String> wineIds, int oldIndex, int newIndex) {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    
    if (oldIndex >= 0 && oldIndex < wineIds.length && 
        newIndex >= 0 && newIndex < wineIds.length) {
      final movedId = wineIds.removeAt(oldIndex);
      wineIds.insert(newIndex, movedId);
      
      // Update order indices for all wines in this category
      for (int i = 0; i < wineIds.length; i++) {
        _wineOrder[wineIds[i]] = i;
      }
      notifyListeners();
    }
  }

  List<Wine> getSortedWines(List<Wine> wines, String sortBy) {
    final sorted = List<Wine>.from(wines);
    if (sortBy == 'name') {
      sorted.sort((a, b) => a.displayName.compareTo(b.displayName));
    } else if (sortBy == 'year') {
      sorted.sort((a, b) {
        final yearA = int.tryParse(a.year) ?? 0;
        final yearB = int.tryParse(b.year) ?? 0;
        return yearB.compareTo(yearA); // Descending (newest first)
      });
    }
    return sorted;
  }

  bool isNewWine(Wine wine) {
    // A wine is "new" if it doesn't have a summary (nose, palate, finish are empty)
    return wine.nose.isEmpty && wine.palate.isEmpty && wine.finish.isEmpty;
  }

  void addDescription(String wineId, WineDescription description) {
    final wineIndex = _wines.indexWhere((w) => w.id == wineId);
    if (wineIndex != -1) {
      final wine = _wines[wineIndex];
      final updatedDescriptions = [description, ...wine.descriptions];
      _wines[wineIndex] = wine.copyWith(descriptions: updatedDescriptions);
      _saveStates();
      notifyListeners();
    }
  }

  void removeDescription(String wineId, String descriptionId) {
    final wineIndex = _wines.indexWhere((w) => w.id == wineId);
    if (wineIndex != -1) {
      final wine = _wines[wineIndex];
      final updatedDescriptions = wine.descriptions.where((d) => d.id != descriptionId).toList();
      _wines[wineIndex] = wine.copyWith(descriptions: updatedDescriptions);
      _saveStates();
      notifyListeners();
    }
  }

  void reorderDescriptions(String wineId, int oldIndex, int newIndex) {
    final wineIndex = _wines.indexWhere((w) => w.id == wineId);
    if (wineIndex != -1) {
      final wine = _wines[wineIndex];
      if (oldIndex < newIndex) {
        newIndex -= 1;
      }
      final updatedDescriptions = List<WineDescription>.from(wine.descriptions);
      final item = updatedDescriptions.removeAt(oldIndex);
      updatedDescriptions.insert(newIndex, item);
      _wines[wineIndex] = wine.copyWith(descriptions: updatedDescriptions);
      _saveStates();
      notifyListeners();
    }
  }
}
