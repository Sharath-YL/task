import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/storage/session_manager.dart';
import '../../core/utils/result.dart';
import '../models/magic_slide_request.dart';
import '../models/magic_slide_response.dart';

class MagicSlidesRepository {
  MagicSlidesRepository({required SessionManager sessionManager})
    : _sessionManager = sessionManager;

  final SessionManager _sessionManager;
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.magicslides.app',
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );

  Future<Result<MagicSlideResponse>> generateSlides(
    MagicSlideRequest request,
  ) async {
    try {
      await _sessionManager.saveLastTopic(request.topic);
      final response = await _dio.post(
        '/public/api/ppt_from_topic',
        data: request.toJson(),
      );
      final data = MagicSlideResponse.fromJson(response.data);
      return Success(data);
    } catch (err, stack) {
      return Failure(err, stack);
    }
  }

  Future<Result<File>> downloadFile(String url, String filename) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$filename');
      await _dio.download(url, file.path);
      return Success(file);
    } catch (err, stack) {
      return Failure(err, stack);
    }
  }
}
