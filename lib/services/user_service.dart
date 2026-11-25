import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class UserService {
  // Endereço do servidor Spring Boot (Certifica-te que o IP está correto e na mesma rede)
  static const String baseUrl = 'http://192.168.2.14:8080/api/users';

  // 1. Criar / Registar nova conta (Agora com specifications)
  static Future<bool> registarUsuario({
    required String name,
    required String email,
    required String password,
    required String
    specifications, // Adicionado para receber o perfil escolhido
  }) async {
    try {
      final cleanEmail = email.trim();
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': cleanEmail,
          'password': password,
          'specifications':
              specifications, // Envia o perfil selecionado para o banco
        }),
      );

      print('Status Code Registo: ${response.statusCode}');
      print('Resposta Registo: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_email', cleanEmail);
        return true;
      }

      return false;
    } catch (e) {
      print('Erro ao tentar registar utilizador: $e');
      return false;
    }
  }

  // 2. Realizar o Login na aplicação (Com limpeza de espaços no e-mail)
  static Future<bool> fazerLogin({
    required String email,
    required String password,
  }) async {
    try {
      final cleanEmail = email
          .trim(); // Remove espaços acidentais do teclado do telemóvel

      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': cleanEmail, 'password': password}),
      );

      print('Status Code Login: ${response.statusCode}');
      print('Resposta Login: ${response.body}');

      if (response.statusCode == 200) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
          'user_email',
          cleanEmail,
        ); // Guarda o e-mail para carregar o perfil depois
        return true;
      }

      return false;
    } catch (e) {
      print('Erro de conexão ao fazer login: $e');
      return false;
    }
  }

  // 3. Busca os dados completos do usuário pelo e-mail salvo (Perfil e Especificações).
  static Future<dynamic> obterDadosUsuario() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final emailSalvo = prefs.getString('user_email');

      if (emailSalvo == null || emailSalvo.isEmpty) {
        return null;
      }

      final response = await http.get(
        Uri.parse('$baseUrl/email/${Uri.encodeComponent(emailSalvo)}'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      print('Erro na busca do usuário: ${response.statusCode}');
      return null;
    } catch (e) {
      print('Erro ao buscar dados do usuário: $e');
      return null;
    }
  }

  // 4. Atualiza peso, altura e idade no banco de dados.
  static Future<bool> atualizarMedidas({
    required String peso,
    required String altura,
    required String idade,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final emailSalvo = prefs.getString('user_email');

      if (emailSalvo == null || emailSalvo.isEmpty) {
        return false;
      }

      final response = await http.put(
        Uri.parse('$baseUrl/update-metrics'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': emailSalvo,
          'weight': peso,
          'height': altura,
          'age': idade,
        }),
      );

      if (response.statusCode == 200) {
        return true;
      }

      print('Erro ao atualizar medidas: ${response.statusCode}');
      print('Resposta do servidor: ${response.body}');

      return false;
    } catch (e) {
      print('Erro ao atualizar medidas no banco: $e');
      return false;
    }
  }
}
