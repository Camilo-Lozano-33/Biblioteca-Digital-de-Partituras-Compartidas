// lib/constants/api.dart
// Única fuente de verdad para el backend API
class ApiConfig {
  // Para desarrollo local
  static const String baseUrl = 'http://localhost:8081';

  // Endpoints
  static String get partituras => '$baseUrl/api/partituras';
}