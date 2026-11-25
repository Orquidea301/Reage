
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class AuthService {
  static const String baseUrl = 'http://192.168.2.14:8080/api/users';

  // Registrar usuário
  static Future<bool> register(
    String name,
    String email,
    String password,
    String specifications,
  ) async {
    try {
      final body = jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'specifications': specifications,
      });

      print('===== REGISTRO =====');
      print('Nome: $name');
      print('Email: $email');
      print('Perfil: $specifications');
      print('JSON enviado: $body');

      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      print('Status: ${response.statusCode}');
      print('Resposta: ${response.body}');

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('Erro no registro: $e');
      return false;
    }
  }

  // Fazer login
  static Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      print('===== LOGIN =====');
      print('Status: ${response.statusCode}');
      print('Resposta: ${response.body}');

      return response.statusCode == 200;
    } catch (e) {
      print('Erro no login: $e');
      return false;
    }
  }

  // Atualizar dados do perfil
  static Future<bool> updateProfile({
    required String email,
    required String weight,
    required String height,
    required String age,
    required String goal,
    required String activityLevel,
    required String bodyConcerns,
    String? specifications,
  }) async {
    try {
      final Map<String, dynamic> data = {
        'email': email,
        'weight': weight,
        'height': height,
        'age': age,
        'goal': goal,
        'activityLevel': activityLevel,
        'bodyConcerns': bodyConcerns,
      };

      // Enviar specifications somente se houver valor
      if (specifications != null && specifications.isNotEmpty) {
        data['specifications'] = specifications;
      }

      final body = jsonEncode(data);

      print('===== ATUALIZAÇÃO DO PERFIL =====');
      print('Email: $email');
      print('Desconfortos: $bodyConcerns');
      print('Specifications: $specifications');

      // MOSTRA O JSON QUE ESTÁ SENDO ENVIADO
      print('JSON ENVIADO: $body');

      final response = await http.put(
        Uri.parse('$baseUrl/update-metrics'),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      print('===== RESPOSTA DO BACKEND =====');
      print('Status: ${response.statusCode}');
      print('Resposta: ${response.body}');

      return response.statusCode == 200;
    } catch (e) {
      print('Erro ao atualizar perfil: $e');
      return false;
    }
  }

  // Enviar foto de perfil para a API
  static Future<String?> uploadProfilePhoto({
    required String email,
    required File photo,
  }) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/upload-photo'),
      );

      request.fields['email'] = email;

      request.files.add(
        await http.MultipartFile.fromPath(
          'photo',
          photo.path,
        ),
      );

      print('===== ENVIO DA FOTO =====');
      print('Email: $email');
      print('Arquivo: ${photo.path}');

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('Status: ${response.statusCode}');
      print('Resposta: ${response.body}');

      if (response.statusCode == 200) {
        return response.body.replaceAll('"', '');
      }

      return null;
    } catch (e) {
      print('Erro ao enviar foto: $e');
      return null;
    }
  }
}

