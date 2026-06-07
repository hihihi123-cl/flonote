class EditorMediaItem {
  final String type;
  String displayName;
  String filePath;

  EditorMediaItem({
    required this.type,
    required this.displayName,
    this.filePath = '',
  });

  String get markerType {
    switch (type) {
      case 'image':
        return 'img';
      case 'audio':
        return 'aud';
      default:
        return type;
    }
  }

  static String fileNameFromPath(String path) {
    return path.split('\\').last.split('/').last;
  }
}
