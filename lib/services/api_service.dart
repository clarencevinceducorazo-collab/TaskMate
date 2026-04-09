import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/news_model.dart';

class ApiService {
  static const String _apiKey = '9d94153ad4c446598e45bc7ce88d53d2';
  static const String _baseUrl = 'https://newsapi.org/v2';

  Future<List<NewsArticle>> fetchTopNews() async {
    final url = Uri.parse('$_baseUrl/top-headlines?country=us&apiKey=$_apiKey');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        final List<dynamic> articles = jsonData['articles'];
        return articles
            .where((a) => a['title'] != null && a['title'] != '[Removed]')
            .map((a) => NewsArticle.fromJson(a))
            .toList();
      } else {
        throw Exception('Failed to load news. Status: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }
}
