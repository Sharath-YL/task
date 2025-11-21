class MagicSlideRequest {
  MagicSlideRequest({
    required this.topic,
    required this.email,
    required this.accessId,
    required this.template,
    required this.slideCount,
    required this.language,
    required this.includeAiImages,
    required this.includeGoogleImages,
    required this.includeGoogleText,
    required this.imagePerSlide,
    required this.model,
    required this.presentationFor,
    this.watermarkHeight,
    this.watermarkWidth,
    this.watermarkUrl,
    this.watermarkPosition,
  });

  final String topic;
  final String email;
  final String accessId;
  final String template;
  final int slideCount;
  final String language;
  final bool includeAiImages;
  final bool includeGoogleImages;
  final bool includeGoogleText;
  final bool imagePerSlide;
  final String model;
  final String presentationFor;
  final double? watermarkWidth;
  final double? watermarkHeight;
  final String? watermarkUrl;
  final String? watermarkPosition;

  Map<String, dynamic> toJson() {
    return {
      'topic': topic,
      'email': email,
      'accessId': accessId,
      'template': template,
      'slideCount': slideCount,
      'language': language,
      'aiImages': includeAiImages,
      'googleImages': includeGoogleImages,
      'googleText': includeGoogleText,
      'imagePerSlide': imagePerSlide,
      'model': model,
      'presentationFor': presentationFor,
      'watermark': {
        if (watermarkWidth != null) 'width': watermarkWidth,
        if (watermarkHeight != null) 'height': watermarkHeight,
        if (watermarkUrl != null) 'brandURL': watermarkUrl,
        if (watermarkPosition != null) 'position': watermarkPosition,
      },
    };
  }
}
