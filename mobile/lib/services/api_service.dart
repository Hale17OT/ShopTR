import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class ApiService {
  // Platform-specific base URL
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:3000/api';
    } else if (Platform.isAndroid) {
      // Android emulator uses 10.0.2.2 to access host machine's localhost
      // For physical device, replace with your computer's IP address
      return 'http://10.0.2.2:3000/api';
      // For physical Android device, use: 'http://YOUR_COMPUTER_IP:3000/api'
    } else if (Platform.isIOS) {
      // iOS simulator can use localhost
      return 'http://localhost:3000/api';
      // For physical iOS device, use: 'http://YOUR_COMPUTER_IP:3000/api'
    }
    return 'http://localhost:3000/api';
  }

  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static Map<String, String> _getHeaders({bool includeAuth = true}) {
    final headers = {
      'Content-Type': 'application/json',
    };
    
    if (includeAuth) {
      // Token will be added in each request
    }
    
    return headers;
  }

  static Future<dynamic> _makeRequest(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
    bool requireAuth = true,
  }) async {
    final token = await _getToken();
    final headers = _getHeaders(includeAuth: requireAuth);
    
    if (requireAuth && token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    final url = Uri.parse('$baseUrl$endpoint');
    http.Response response;

    switch (method.toUpperCase()) {
      case 'GET':
        response = await http.get(url, headers: headers);
        break;
      case 'POST':
        response = await http.post(
          url,
          headers: headers,
          body: body != null ? jsonEncode(body) : null,
        );
        break;
      case 'PUT':
        response = await http.put(
          url,
          headers: headers,
          body: body != null ? jsonEncode(body) : null,
        );
        break;
      case 'DELETE':
        response = await http.delete(url, headers: headers);
        break;
      default:
        throw Exception('Unsupported HTTP method');
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) {
        return {};
      }
      return jsonDecode(response.body);
    } else {
      final errorBody = response.body.isNotEmpty 
          ? jsonDecode(response.body) 
          : <String, dynamic>{};
      if (errorBody is Map && errorBody.containsKey('error')) {
        throw Exception(errorBody['error']);
      }
      throw Exception('Request failed');
    }
  }

  // Auth
  static Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _makeRequest(
      'POST',
      '/auth/login',
      body: {'email': email, 'password': password},
      requireAuth: false,
    ) as Map<String, dynamic>;
    return {
      'token': response['token'],
      'user': response['user'], // Keep as Map, not string
    };
  }

  static Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    return await _makeRequest(
      'POST',
      '/auth/register',
      body: data,
      requireAuth: false,
    ) as Map<String, dynamic>;
  }

  // Categories
  static Future<List<dynamic>> getCategories(int companyId) async {
    final response = await _makeRequest('GET', '/company/$companyId/categories');
    if (response is List) {
      return response;
    } else if (response is Map && response.containsKey('error')) {
      throw Exception(response['error']);
    }
    return [];
  }

  static Future<Map<String, dynamic>> createCategory(int companyId, String name) async {
    return await _makeRequest('POST', '/company/$companyId/categories', body: {'name': name}) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> updateCategory(int companyId, int id, String name) async {
    return await _makeRequest('PUT', '/company/$companyId/categories/$id', body: {'name': name}) as Map<String, dynamic>;
  }

  static Future<void> deleteCategory(int companyId, int id) async {
    await _makeRequest('DELETE', '/company/$companyId/categories/$id');
  }

  // Products
  static Future<List<dynamic>> getProducts(int companyId, {String? search, int? categoryId}) async {
    String endpoint = '/company/$companyId/products';
    final queryParams = <String>[];
    
    if (search != null && search.isNotEmpty) {
      queryParams.add('search=${Uri.encodeComponent(search)}');
    }
    
    if (categoryId != null) {
      queryParams.add('categoryId=$categoryId');
    }
    
    if (queryParams.isNotEmpty) {
      endpoint += '?${queryParams.join('&')}';
    }
    
    final response = await _makeRequest('GET', endpoint);
    if (response is List) {
      return response;
    } else if (response is Map && response.containsKey('error')) {
      throw Exception(response['error']);
    }
    return [];
  }

  static Future<Map<String, dynamic>> getProduct(int companyId, int id) async {
    return await _makeRequest('GET', '/company/$companyId/products/$id') as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> createProduct(int companyId, Map<String, dynamic> data) async {
    return await _makeRequest('POST', '/company/$companyId/products', body: data) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> updateProduct(int companyId, int id, Map<String, dynamic> data) async {
    return await _makeRequest('PUT', '/company/$companyId/products/$id', body: data) as Map<String, dynamic>;
  }

  static Future<void> deleteProduct(int companyId, int id) async {
    await _makeRequest('DELETE', '/company/$companyId/products/$id');
  }

  // Suppliers
  static Future<List<dynamic>> getSuppliers(int companyId) async {
    final response = await _makeRequest('GET', '/company/$companyId/suppliers');
    if (response is List) {
      return response;
    } else if (response is Map && response.containsKey('error')) {
      throw Exception(response['error']);
    }
    return [];
  }

  static Future<Map<String, dynamic>> createSupplier(int companyId, String name, String? contactInfo) async {
    return await _makeRequest('POST', '/company/$companyId/suppliers', body: {
      'name': name,
      'contact_info': contactInfo,
    }) as Map<String, dynamic>;
  }

  // Inventory
  static Future<Map<String, dynamic>> restock(int companyId, int productId, int quantity, String? note) async {
    return await _makeRequest('POST', '/company/$companyId/inventory/restock', body: {
      'product_id': productId,
      'quantity': quantity,
      'note': note,
    }) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> stockOut(int companyId, int productId, int quantity, String? note) async {
    return await _makeRequest('POST', '/company/$companyId/inventory/stock-out', body: {
      'product_id': productId,
      'quantity': quantity,
      'note': note,
    }) as Map<String, dynamic>;
  }

  static Future<List<dynamic>> getInventoryLogs(int companyId) async {
    final response = await _makeRequest('GET', '/company/$companyId/inventory/logs');
    if (response is List) {
      return response;
    } else if (response is Map && response.containsKey('error')) {
      throw Exception(response['error']);
    }
    return [];
  }

  static Future<Map<String, dynamic>> getDashboard(int companyId) async {
    return await _makeRequest('GET', '/company/$companyId/inventory/dashboard') as Map<String, dynamic>;
  }
}

