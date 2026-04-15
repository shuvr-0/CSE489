import 'package:flutter/material.dart';
import 'app.dart';
import 'services/api_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Attempt to sync offline data on startup
  final apiService = ApiService();
  apiService.syncOfflineData().catchError((e) => debugPrint('Initial sync failed: $e'));

  runApp(const App());
}
