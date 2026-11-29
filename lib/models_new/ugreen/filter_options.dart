class UgreenFilterOptions {
  final List<UgreenFilterOption> countryList;
  final List<UgreenFilterOption> styleList;
  final List<UgreenFilterOption> identifyList;

  const UgreenFilterOptions({
    required this.countryList,
    required this.styleList,
    required this.identifyList,
  });

  static UgreenFilterOptions fromJson(Map<String, dynamic> json) {
    return UgreenFilterOptions(
      countryList:
          (json['country_list'] as List?)
              ?.whereType<Map>()
              .map((e) => UgreenFilterOption.fromJson(e.cast()))
              .toList() ??
          const [],
      styleList:
          (json['style_list'] as List?)
              ?.whereType<Map>()
              .map((e) => UgreenFilterOption.fromJson(e.cast()))
              .toList() ??
          const [],
      identifyList:
          (json['identify_list'] as List?)
              ?.whereType<Map>()
              .map((e) => UgreenFilterOption.fromJson(e.cast()))
              .toList() ??
          const [],
    );
  }

  List<String> tagNames(List<int> countryIds, List<int> styleIds) {
    final countryNames = {for (final item in countryList) item.id: item.name};
    final styleNames = {for (final item in styleList) item.id: item.name};
    final tags = <String>{};
    for (final id in countryIds) {
      final name = countryNames[id];
      if (id != 0 && name != null && name.isNotEmpty) {
        tags.add(name);
      }
    }
    for (final id in styleIds) {
      final name = styleNames[id];
      if (id != 0 && name != null && name.isNotEmpty) {
        tags.add(name);
      }
    }
    return tags.toList();
  }
}

class UgreenFilterOption {
  final int id;
  final String name;

  const UgreenFilterOption({
    required this.id,
    required this.name,
  });

  static UgreenFilterOption fromJson(Map<String, dynamic> json) {
    return UgreenFilterOption(
      id: json['ID'] as int,
      name: json['Name'] as String,
    );
  }
}
