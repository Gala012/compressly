class HistoryEntity {
  final int? id;
  final String feature;
  final String inputPath;
  final String outputPath;
  final String? thumbnailPath;
  final String createdAt;
  const HistoryEntity({
    this.id,
    required this.feature,
    required this.inputPath,
    required this.outputPath,
    this.thumbnailPath,
    required this.createdAt,
  });
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'feature': feature,
      'input_path': inputPath,
      'output_path': outputPath,
      'thumbnail_path': thumbnailPath,
      'created_at': createdAt,
    };
  }
  factory HistoryEntity.fromMap(Map<String, dynamic> map) {
    return HistoryEntity(
      id: map['id'] as int?,
      feature: map['feature'] as String,
      inputPath: map['input_path'] as String,
      outputPath: map['output_path'] as String,
      thumbnailPath: map['thumbnail_path'] as String?,
      createdAt: map['created_at'] as String,
    );
  }
}
class CustomTemplateEntity {
  final int? id;
  final String name;
  final String? description;
  final String mediaType;
  final String? outputFormat;
  final String? qualityLevel;
  final int? width;
  final int? height;
  final String? resolution;
  final String? audioBitrate;
  final int? targetSizeKb;
  final String createdAt;
  const CustomTemplateEntity({
    this.id,
    required this.name,
    this.description,
    required this.mediaType,
    this.outputFormat,
    this.qualityLevel,
    this.width,
    this.height,
    this.resolution,
    this.audioBitrate,
    this.targetSizeKb,
    required this.createdAt,
  });
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'description': description,
      'media_type': mediaType,
      'output_format': outputFormat,
      'quality_level': qualityLevel,
      'width': width,
      'height': height,
      'resolution': resolution,
      'audio_bitrate': audioBitrate,
      'target_size_kb': targetSizeKb,
      'created_at': createdAt,
    };
  }
  factory CustomTemplateEntity.fromMap(Map<String, dynamic> map) {
    return CustomTemplateEntity(
      id: map['id'] as int?,
      name: map['name'] as String,
      description: map['description'] as String?,
      mediaType: map['media_type'] as String,
      outputFormat: map['output_format'] as String?,
      qualityLevel: map['quality_level'] as String?,
      width: map['width'] as int?,
      height: map['height'] as int?,
      resolution: map['resolution'] as String?,
      audioBitrate: map['audio_bitrate'] as String?,
      targetSizeKb: map['target_size_kb'] as int?,
      createdAt: map['created_at'] as String,
    );
  }
}
