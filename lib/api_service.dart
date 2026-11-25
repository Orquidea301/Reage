import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiService {
  // Use o IP que você descobriu com o comando hostname -I
  static const String baseUrl = 'http://192.168.2.14:8080/api/reminders';

  // Buscar todos os lembretes do banco
  static Future<List<dynamic>> getReminders() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      print('Erro ao buscar: $e');
    }
    return [];
  }

  // Salvar um novo lembrete no MariaDB via Spring Boot
  static Future<bool> addReminder(String title, String time) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'title': title,
          'reminderTime': time,
          'active': true,
        }),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('Erro ao salvar: $e');
      return false;
    }
  }
}
