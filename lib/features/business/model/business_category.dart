class BusinessCategory {
  const BusinessCategory({
    required this.id,
    required this.name,
    required this.iconName,
    required this.isCustom,
  });

  factory BusinessCategory.fromJson(Map<String, dynamic> json) {
    return BusinessCategory(
      id: json['id'] as String,
      name: json['name'] as String,
      iconName: json['iconName'] as String,
      isCustom: json['isCustom'] as bool,
    );
  }

  final String id;
  final String name;
  final String iconName;
  final bool isCustom;

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'iconName': iconName, 'isCustom': isCustom};
  }

  @override
  bool operator ==(Object other) {
    return other is BusinessCategory && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
