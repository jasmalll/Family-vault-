class FamilyMember {
  final String id;
  final String name;
  final String iconName;
  final DateTime createdAt;

  FamilyMember({
    required this.id,
    required this.name,
    required this.iconName,
    required this.createdAt,
  });

  factory FamilyMember.fromMap(Map<String, dynamic> map) {
    return FamilyMember(
      id: map['id'] as String,
      name: map['name'] as String,
      iconName: (map['icon_name'] as String?) ?? 'person',
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon_name': iconName,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
