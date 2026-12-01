class MemberDocument {
  final String id;
  final String memberId;
  final String title;
  final String fileType; // 'image', 'pdf', 'note'
  final String? fileName;
  final String? textData;
  final DateTime createdAt;

  MemberDocument({
    required this.id,
    required this.memberId,
    required this.title,
    required this.fileType,
    this.fileName,
    this.textData,
    required this.createdAt,
  });

  factory MemberDocument.fromMap(Map<String, dynamic> map) {
    return MemberDocument(
      id: map['id'] as String,
      memberId: map['member_id'] as String,
      title: map['title'] as String,
      fileType: map['file_type'] as String,
      fileName: map['file_name'] as String?,
      textData: map['text_data'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'member_id': memberId,
      'title': title,
      'file_type': fileType,
      'file_name': fileName,
      'text_data': textData,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
