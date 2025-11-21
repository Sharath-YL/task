class MagicSlideResponse {
  MagicSlideResponse({
    required this.status,
    required this.message,
    required this.pdfUrl,
  });

  final String status;
  final String message;
  final String pdfUrl;

  factory MagicSlideResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;
    final url =
        data['pdfUrl'] ?? data['pptUrl'] ?? data['downloadUrl'] ?? data['file'];

    if (url == null) {
      throw const FormatException('MagicSlides response missing a file URL.');
    }

    return MagicSlideResponse(
      status: json['status']?.toString() ?? 'ok',
      message: json['message']?.toString() ?? '',
      pdfUrl: url.toString(),
    );
  }
}
