import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/env.dart';
import '../../core/services/service_locator.dart';
import '../../core/storage/session_manager.dart';
import '../../core/utils/result.dart';
import '../../data/models/magic_slide_request.dart';
import '../../data/repositories/magic_slides_repository.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({MagicSlidesRepository? repository})
    : _repository = repository ?? sl<MagicSlidesRepository>() {
    topicController.text = sl.get<SessionManager>().lastTopic;
  }

  final MagicSlidesRepository _repository;

  final topicController = TextEditingController();
  final presentationForController = TextEditingController(text: 'student');
  final watermarkUrlController = TextEditingController();
  final watermarkPositionController = TextEditingController(
    text: 'bottom-right',
  );

  TemplateOption _selectedTemplate = TemplateCatalog.defaultTemplate;
  TemplateOption get selectedTemplate => _selectedTemplate;

  int _slideCount = 12;
  String _language = 'en';
  bool _aiImages = true;
  bool _imagePerSlide = false;
  bool _googleImages = false;
  bool _googleText = false;
  bool _isLoading = false;
  bool _hasGenerated = false;
  String _model = 'gpt-4';
  double? _watermarkWidth;
  double? _watermarkHeight;

  bool get isLoading => _isLoading;
  bool get hasGenerated => _hasGenerated;
  int get slideCount => _slideCount;
  String get language => _language;
  bool get aiImages => _aiImages;
  bool get imagePerSlide => _imagePerSlide;
  bool get googleImages => _googleImages;
  bool get googleText => _googleText;
  String get model => _model;
  double? get watermarkWidth => _watermarkWidth;
  double? get watermarkHeight => _watermarkHeight;

  String? _latestFileUrl;
  String? get latestFileUrl => _latestFileUrl;
  File? _downloadedFile;
  File? get downloadedFile => _downloadedFile;
  String? _error;
  String? get error => _error;

  void updateTemplate(TemplateOption option) {
    _selectedTemplate = option;
    notifyListeners();
  }

  void updateSlideCount(double value) {
    _slideCount = value.round().clamp(1, 50);
    notifyListeners();
  }

  void updateLanguage(String value) {
    _language = value;
    notifyListeners();
  }

  void updateModel(String value) {
    _model = value;
    notifyListeners();
  }

  void toggleAiImages(bool value) {
    _aiImages = value;
    notifyListeners();
  }

  void toggleImagePerSlide(bool value) {
    _imagePerSlide = value;
    notifyListeners();
  }

  void toggleGoogleImages(bool value) {
    _googleImages = value;
    notifyListeners();
  }

  void toggleGoogleText(bool value) {
    _googleText = value;
    notifyListeners();
  }

  void updateWatermarkWidth(String value) {
    _watermarkWidth = double.tryParse(value);
  }

  void updateWatermarkHeight(String value) {
    _watermarkHeight = double.tryParse(value);
  }

  Future<Result<String>> generateSlides(String userEmail) async {
    if (topicController.text.trim().isEmpty) {
      _error = 'Please enter a topic before generating.';
      notifyListeners();
      return Failure(Exception(_error));
    }

    _setLoading(true);
    try {
      final request = MagicSlideRequest(
        topic: topicController.text.trim(),
        email: EnvConfig.magicSlidesEmail,
        accessId: EnvConfig.magicSlidesAccessId,
        template: _selectedTemplate.value,
        slideCount: _slideCount,
        language: _language,
        includeAiImages: _aiImages,
        includeGoogleImages: _googleImages,
        includeGoogleText: _googleText,
        imagePerSlide: _imagePerSlide,
        model: _model,
        presentationFor: presentationForController.text.trim(),
        watermarkHeight: _watermarkHeight,
        watermarkWidth: _watermarkWidth,
        watermarkUrl: watermarkUrlController.text.trim().isEmpty
            ? null
            : watermarkUrlController.text.trim(),
        watermarkPosition: watermarkPositionController.text.trim().isEmpty
            ? null
            : watermarkPositionController.text.trim(),
      );
      final result = await _repository.generateSlides(request);
      if (result.isSuccess) {
        _latestFileUrl = result.data!.pdfUrl;
        _hasGenerated = true;
        _error = null;
        notifyListeners();
        return Success(_latestFileUrl!);
      } else {
        _error = result.error.toString();
        notifyListeners();
        return Failure(result.error!);
      }
    } finally {
      _setLoading(false);
    }
  }

  Future<Result<File>> downloadPresentation() async {
    if (_latestFileUrl == null) {
      return Failure(Exception('No file yet.'));
    }
    final filename =
        'magic_slides_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final result = await _repository.downloadFile(_latestFileUrl!, filename);
    if (result.isSuccess) {
      _downloadedFile = result.data;
      notifyListeners();
    }
    return result;
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    topicController.dispose();
    presentationForController.dispose();
    watermarkUrlController.dispose();
    watermarkPositionController.dispose();
    super.dispose();
  }
}
