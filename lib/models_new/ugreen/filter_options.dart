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
