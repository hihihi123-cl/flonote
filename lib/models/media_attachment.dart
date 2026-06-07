class MediaAttachment {
  String type;
  String path;
  String displayName;
  int imageWidth;

  MediaAttachment({
    required this.type,
    required this.path,
    required this.displayName,
    this.imageWidth = 0,
  });

  Map<String, dynamic> toMap() => {
    'type': type,
    'path': path,
    'displayName': displayName,
    'imageWidth': imageWidth,
  };

  factory MediaAttachment.fromMap(Map<String, dynamic> map) => MediaAttachment(
    type: map['type'] as String,
    path: map['path'] as String,
    displayName: map['displayName'] as String? ??
        map['path'].toString().split('\\').last.split('/').last,
    imageWidth: (map['imageWidth'] as num?)?.toInt() ?? 0,
  );
}
