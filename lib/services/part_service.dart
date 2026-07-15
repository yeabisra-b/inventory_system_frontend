import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/part.dart';
import 'api_config.dart';

class PartService {
  Future<List<Part>> getParts() async {
    final response = await http.get(Uri.parse('${ApiConfig.baseUrl}/parts'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Part.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load parts');
    }
  }

  Future<Part> getPart(int id) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/parts/$id'),
    );
    if (response.statusCode == 200) {
      return Part.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load part');
    }
  }

  Future<Part> createPart(Part part) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/parts'),
      headers: ApiConfig.headers,
      body: jsonEncode(part.toJson()),
    );
    if (response.statusCode == 201) {
      return Part.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create part');
    }
  }

  Future<Part> updatePart(int id, Part part) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/parts/$id'),
      headers: ApiConfig.headers,
      body: jsonEncode(part.toJson()),
    );
    if (response.statusCode == 200) {
      return Part.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update part');
    }
  }

  Future<void> deactivatePart(int id) async {
    final response = await http.patch(
      Uri.parse('${ApiConfig.baseUrl}/parts/$id/deactivate'),
    );
    if (response.statusCode != 200 && response.statusCode != 204) {
      try {
        final data = jsonDecode(response.body);
        if (data['message'] != null) {
          throw Exception(data['message']);
        }
      } catch (e) {
        if (e is Exception) rethrow;
      }
      throw Exception('Failed to deactivate part');
    }
  }

  Future<void> activatePart(int id) async {
    final response = await http.patch(
      Uri.parse('${ApiConfig.baseUrl}/parts/$id/activate'),
      headers: ApiConfig.headers,
    );
    if (response.statusCode != 200) {
      try {
        final data = jsonDecode(response.body);
        if (data['message'] != null) {
          throw Exception(data['message']);
        }
      } catch (e) {
        if (e is Exception) rethrow;
      }
      throw Exception('Failed to activate part');
    }
  }

  Future<List<Part>> searchParts(String query, {String? category}) async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/parts/search',
    ).replace(queryParameters: {'q': query, 'category': ?category});
    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Part.fromJson(json)).toList();
    } else {
      throw Exception('Failed to search parts');
    }
  }
}
