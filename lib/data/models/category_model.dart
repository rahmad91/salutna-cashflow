class CategoryModel {
  final String id;
  final String name;

  const CategoryModel({required this.id, required this.name});

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? 'Lainnya',
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
      };
}
