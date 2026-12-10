class ModuleCategory {
  const ModuleCategory({required this.id, required this.name});

  final String id;
  final String name;

  factory ModuleCategory.fromMap(String id, Map<String, dynamic> data) {
    return ModuleCategory(id: id, name: data['name'] as String? ?? '');
  }

  Map<String, dynamic> toMap() {
    return {'name': name};
  }
}
