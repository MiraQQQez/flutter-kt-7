import 'package:dio/dio.dart';
import '../models/user_model.dart';

/// API сервис для работы с пользователями
class ApiService {
  late final Dio _dio;
  
  // Базовый URL API (используем JSONPlaceholder для примера)
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';

  ApiService() {
    // Инициализация DIO с настройками
    _dio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Добавление интерцептора для логирования
    _dio.interceptors.add(LogInterceptor(
      request: true,
      requestHeader: true,
      requestBody: true,
      responseHeader: true,
      responseBody: true,
      error: true,
    ));
  }

  /// Получение списка всех пользователей
  Future<List<User>> getUsers() async {
    try {
      final response = await _dio.get('/users');
      
      if (response.statusCode == 200) {
        List<dynamic> jsonData = response.data;
        return jsonData.map((json) => User.fromJson(json)).toList();
      } else {
        throw Exception('Ошибка загрузки данных: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('Неизвестная ошибка: $e');
    }
  }

  /// Получение пользователя по ID
  Future<User> getUserById(int id) async {
    try {
      final response = await _dio.get('/users/$id');
      
      if (response.statusCode == 200) {
        return User.fromJson(response.data);
      } else {
        throw Exception('Ошибка загрузки данных: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('Неизвестная ошибка: $e');
    }
  }

  /// Создание нового пользователя
  Future<User> createUser(User user) async {
    try {
      final response = await _dio.post(
        '/users',
        data: user.toJson(),
      );
      
      if (response.statusCode == 201) {
        return User.fromJson(response.data);
      } else {
        throw Exception('Ошибка создания пользователя: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('Неизвестная ошибка: $e');
    }
  }

  /// Обновление пользователя
  Future<User> updateUser(User user) async {
    try {
      final response = await _dio.put(
        '/users/${user.id}',
        data: user.toJson(),
      );
      
      if (response.statusCode == 200) {
        return User.fromJson(response.data);
      } else {
        throw Exception('Ошибка обновления пользователя: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('Неизвестная ошибка: $e');
    }
  }

  /// Удаление пользователя
  Future<bool> deleteUser(int id) async {
    try {
      final response = await _dio.delete('/users/$id');
      
      if (response.statusCode == 200) {
        return true;
      } else {
        throw Exception('Ошибка удаления пользователя: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('Неизвестная ошибка: $e');
    }
  }

  /// Обработка ошибок DIO
  String _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'Превышено время ожидания подключения';
      case DioExceptionType.sendTimeout:
        return 'Превышено время ожидания отправки';
      case DioExceptionType.receiveTimeout:
        return 'Превышено время ожидания ответа';
      case DioExceptionType.badResponse:
        return 'Ошибка сервера: ${error.response?.statusCode}';
      case DioExceptionType.cancel:
        return 'Запрос отменен';
      case DioExceptionType.connectionError:
        return 'Ошибка подключения к серверу';
      case DioExceptionType.unknown:
        return 'Неизвестная ошибка: ${error.message}';
      default:
        return 'Произошла ошибка при выполнении запроса';
    }
  }
}
