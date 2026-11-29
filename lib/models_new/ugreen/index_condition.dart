class UgreenIndexConditionData {
  final List<UgreenConditionFilter> filter;

  const UgreenIndexConditionData({required this.filter});
}

class UgreenConditionFilter {
  final String field;
  final List<UgreenConditionValue> values;

  const UgreenConditionFilter({
    required this.field,
    required this.values,
  });
}

class UgreenConditionValue {
  final String name;
  final dynamic keyword;

  const UgreenConditionValue({
    required this.name,
    required this.keyword,
  });
}
