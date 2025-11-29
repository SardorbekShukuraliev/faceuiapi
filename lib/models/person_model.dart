class Person {
  final String id;
  final String personId;
  final String name;
  final String listType;
  final DateTime createdAt;
  final String? imageUrl;  // Добавляем поле для URL фото
  final bool isActive;

  Person({
    required this.id,
    required this.personId,
    required this.name,
    required this.listType,
    required this.createdAt,
    this.imageUrl,
    this.isActive = true,
  });

  factory Person.fromJson(Map<String, dynamic> json) {
    return Person(
      id: json['id']?.toString() ?? '',
      personId: json['person_id'] ?? '',
      name: json['name'] ?? '',
      listType: json['list_type'] ?? 'white',
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toString()),
      imageUrl: json['image_url'],  // Получаем URL фото из JSON
      isActive: json['is_active'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'person_id': personId,
      'name': name,
      'list_type': listType,
      'created_at': createdAt.toIso8601String(),
      'image_url': imageUrl,
      'is_active': isActive,
    };
  }

  Person copyWith({
    String? id,
    String? personId,
    String? name,
    String? listType,
    DateTime? createdAt,
    String? imageUrl,
    bool? isActive,
  }) {
    return Person(
      id: id ?? this.id,
      personId: personId ?? this.personId,
      name: name ?? this.name,
      listType: listType ?? this.listType,
      createdAt: createdAt ?? this.createdAt,
      imageUrl: imageUrl ?? this.imageUrl,
      isActive: isActive ?? this.isActive,
    );
  }
}