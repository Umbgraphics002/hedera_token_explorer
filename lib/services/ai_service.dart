import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AiService {
  final String? _key = dotenv.env['OPENAI_API_KEY'];

  Future<String> ask(String prompt) async {
    if (_key == null || _key!.isEmpty) {
      throw Exception('OPENAI_API_KEY not set in .env');
    }
    final url = Uri.parse('https://api.openai.com/v1/chat/completions');
    final body = {
      "model": "gpt-4o-mini",
      "messages": [
        {
          "role": "system",
          "content": "You are a helpful assistant for Hedera token data."
        },
        {"role": "user", "content": prompt}
      ],
      "max_tokens": 400,
      "temperature": 0.2,
    };
    final res = await http.post(url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_key',
        },
        body: jsonEncode(body));

    if (res.statusCode != 200) {
      throw Exception('OpenAI error: ${res.statusCode} ${res.body}');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final content = (data['choices']?[0]?['message']?['content']) as String?;
    return content ?? 'No response';
  }
}
