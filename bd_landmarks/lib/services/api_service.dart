import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../models/landmark.dart';
import 'db_service.dart';

class ApiService {
  static const String baseUrl = 'https://labs.anontech.info/cse489/exm3/api.php';
  static const String studentKey = 'A'; // Replace with your actual student ID/Key
  late final Dio _dio;
  final DbService _dbService = DbService();

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
    ));
  }

  String _buildUrl(String action) {
    return '$baseUrl?action=$action&key=$studentKey';
  }

  Future<List<Landmark>> fetchLandmarks() async {
    try {
      final response = await _dio.get(_buildUrl('get_landmarks'));

      if (response.statusCode == 200) {
        final List<dynamic> items = response.data is List ? response.data : (response.data['data'] ?? []);
        final landmarks = items
            .whereType<Map<String, dynamic>>()
            .map(Landmark.fromJson)
            .toList();
        
        // Cache data locally for offline support
        await _dbService.saveLandmarks(landmarks);
        return landmarks;
      } else {
        throw Exception('Server Error');
      }
    } catch (e) {
      debugPrint('Network failed, loading from cache: $e');
      // Offline support: return cached data if network fails
      return await _dbService.getCachedLandmarks();
    }
  }

  Future<Map<String, dynamic>> visitLandmark(String id, String title, double userLat, double userLon) async {
    try {
      final response = await _dio.post(
        _buildUrl('visit_landmark'),
        data: {
          'landmark_id': id,
          'user_lat': userLat,
          'user_lon': userLon,
        },
        options: Options(contentType: Headers.jsonContentType),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final distance = (data['distance'] ?? 0.0).toDouble();
        // Save to local history
        await _dbService.saveVisit(id, title, distance);
        return data;
      } else {
        throw Exception('Visit failed');
      }
    } catch (e) {
      // Offline support: queue visit request
      await _dbService.queueVisit(id, userLat, userLon);
      // Still save to local history with 0 distance for now
      await _dbService.saveVisit(id, title, 0.0);
      return {
        'status': 'queued',
        'message': 'Offline: Visit queued for sync',
        'distance': 0.0
      };
    }
  }

  // Sync queued visits when internet returns
  Future<void> syncOfflineData() async {
    final queued = await _dbService.getQueuedVisits();
    if (queued.isEmpty) return;

    for (var visit in queued) {
      try {
        await _dio.post(
          _buildUrl('visit_landmark'),
          data: {
            'landmark_id': visit['landmark_id'],
            'user_lat': visit['lat'],
            'user_lon': visit['lon'],
          },
        );
      } catch (e) {
        debugPrint('Sync failed for item ${visit['id']}: $e');
      }
    }
    await _dbService.clearQueue();
  }

  Future<bool> createLandmark(Landmark landmark, File? imageFile) async {
    try {
      final formData = FormData.fromMap({
        'title': landmark.title,
        'lat': landmark.lat.toString(),
        'lon': landmark.lon.toString(),
        if (imageFile != null)
          'image': await MultipartFile.fromFile(
            imageFile.path,
            filename: 'upload_${DateTime.now().millisecondsSinceEpoch}.jpg',
          ),
      });

      final response = await _dio.post(_buildUrl('create_landmark'), data: formData);
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error creating landmark: $e');
      return false;
    }
  }

  Future<bool> updateLandmark(Landmark landmark, File? imageFile) async {
    try {
      final formData = FormData.fromMap({
        'id': landmark.id,
        'title': landmark.title,
        'lat': landmark.lat.toString(),
        'lon': landmark.lon.toString(),
        if (imageFile != null)
          'image': await MultipartFile.fromFile(
            imageFile.path,
            filename: 'update_${DateTime.now().millisecondsSinceEpoch}.jpg',
          ),
      });

      // API seems to use the same endpoint or similar for update if id is provided
      // or we use create_landmark with an ID. Based on typical PHP backends:
      final response = await _dio.post(_buildUrl('create_landmark'), data: formData);
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error updating landmark: $e');
      return false;
    }
  }

  Future<bool> deleteLandmark(String id) async {
    try {
      final formData = FormData.fromMap({'id': id});
      final response = await _dio.post(_buildUrl('delete_landmark'), data: formData);
      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Error deleting landmark: $e');
    }
  }

  Future<bool> restoreLandmark(String id) async {
    try {
      final formData = FormData.fromMap({'id': id});
      final response = await _dio.post(_buildUrl('restore_landmark'), data: formData);
      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Error restoring landmark: $e');
    }
  }
}
