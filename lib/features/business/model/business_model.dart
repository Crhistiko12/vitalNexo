class BusinessModel {
  const BusinessModel({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
    this.logoFilename,
  });

  factory BusinessModel.fromJson(Map<String, dynamic> json) {
    return BusinessModel(
      id: json['id'] as String,
      name: json['name'] as String,
      categoryId: json['categoryId'] as String,
      logoFilename: json['logoFilename'] as String?,
      description: json['description'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  final String id;
  final String name;
  final String categoryId;
  final String? logoFilename;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'categoryId': categoryId,
      'logoFilename': logoFilename,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  BusinessModel copyWith({
    String? name,
    String? categoryId,
    String? logoFilename,
    String? description,
    DateTime? updatedAt,
  }) {
    return BusinessModel(
      id: id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      logoFilename: logoFilename ?? this.logoFilename,
      description: description ?? this.description,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
