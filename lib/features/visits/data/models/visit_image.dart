class VisitImage {
  const VisitImage({
    required this.id,
    required this.visitId,
    required this.originalFileName,
    required this.contentType,
    required this.fileSizeInBytes,
    required this.imageUrl,
    required this.uploadedByUserId,
    required this.uploadedByUserName,
    required this.createdAtUtc,
  });

  final String id;
  final String visitId;
  final String originalFileName;
  final String contentType;
  final int fileSizeInBytes;
  final String imageUrl;
  final String uploadedByUserId;
  final String uploadedByUserName;
  final DateTime createdAtUtc;

  factory VisitImage.fromJson(Map<String, dynamic> json) => VisitImage(
        id: json['id'] as String,
        visitId: json['visitId'] as String,
        originalFileName: json['originalFileName'] as String,
        contentType: json['contentType'] as String,
        fileSizeInBytes: json['fileSizeInBytes'] as int,
        imageUrl: json['imageUrl'] as String,
        uploadedByUserId: json['uploadedByUserId'] as String,
        uploadedByUserName: json['uploadedByUserName'] as String,
        createdAtUtc: DateTime.parse(json['createdAtUtc'] as String),
      );
}
