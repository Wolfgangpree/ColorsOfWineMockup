class WineDescription {
  final String id;
  final String source; // Name der Quelle (z.B. "AproposWein", "falstaff")
  final String? url; // Optional URL
  final String text; // Vollständiger Text der Beschreibung
  final bool isUsedForSummary; // Ob für Zusammenfassung verwendet
  final bool isExpanded; // Ob die Beschreibung aufgeklappt ist

  WineDescription({
    required this.id,
    required this.source,
    this.url,
    this.text = '',
    this.isUsedForSummary = false,
    this.isExpanded = false,
  });

  WineDescription copyWith({
    String? id,
    String? source,
    String? url,
    String? text,
    bool? isUsedForSummary,
    bool? isExpanded,
  }) {
    return WineDescription(
      id: id ?? this.id,
      source: source ?? this.source,
      url: url ?? this.url,
      text: text ?? this.text,
      isUsedForSummary: isUsedForSummary ?? this.isUsedForSummary,
      isExpanded: isExpanded ?? this.isExpanded,
    );
  }

  factory WineDescription.fromJson(Map<String, dynamic> json) {
    return WineDescription(
      id: json['id'] as String,
      source: json['source'] as String,
      url: json['url'] as String?,
      text: json['text'] as String? ?? '',
      isUsedForSummary: json['isUsedForSummary'] as bool? ?? false,
      isExpanded: json['isExpanded'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'source': source,
      'url': url,
      'text': text,
      'isUsedForSummary': isUsedForSummary,
      'isExpanded': isExpanded,
    };
  }
}
