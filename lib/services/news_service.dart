import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/news_model.dart';

class NewsService {
  // Use your own API key in a real production app.
  static const String _apiKey = 'c906666be3364f9cb90a2a11b816ba99'; 
  static const String _baseUrl = 'https://newsapi.org/v2/everything';

  Future<List<NewsModel>> fetchCurrencyNews() async {
    try {
      final query = 'currency OR "exchange rate" OR forex';
      final url = Uri.parse('$_baseUrl?q=$query&sortBy=publishedAt&language=en&apiKey=$_apiKey');
      
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final articles = data['articles'] as List;
        
        return articles
            .map((json) => NewsModel.fromJson(json))
            // Filter out articles that have [Removed] as title or empty urls
            .where((news) => news.title.isNotEmpty && news.title != '[Removed]' && news.url.isNotEmpty)
            .toList();
      } else {
        return _getMockNews();
      }
    } catch (e) {
      print('Error fetching news: $e');
      return _getMockNews();
    }
  }

  // Fallback mock data in case API fails or rate limits
  List<NewsModel> _getMockNews() {
    return [
      NewsModel(
        title: 'Dollar Strengthens Against Major Currencies Amid Inflation Data',
        description: 'The US dollar surged to a multi-week high against the Euro and Yen following the latest inflation reports showing resilient economic growth.',
        url: 'https://example.com/news1',
        urlToImage: 'https://images.unsplash.com/photo-1611974789855-9c2a0a7236a3?q=80&w=600&auto=format&fit=crop',
        sourceName: 'Financial Times Mock',
        publishedAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      NewsModel(
        title: 'European Central Bank Hints at Interest Rate Cuts',
        description: 'ECB officials signal potential rate cuts later this year if inflation continues its downward trajectory across the Eurozone.',
        url: 'https://example.com/news2',
        urlToImage: 'https://images.unsplash.com/photo-1526304640581-d334cdbbf45e?q=80&w=600&auto=format&fit=crop',
        sourceName: 'Market Watch Mock',
        publishedAt: DateTime.now().subtract(const Duration(hours: 5)),
      ),
      NewsModel(
        title: 'Pound Sterling Dips Ahead of Bank of England Meeting',
        description: 'Traders are cautious as the BoE prepares to announce its latest monetary policy decision, causing the GBP to slide slightly.',
        url: 'https://example.com/news3',
        urlToImage: 'https://images.unsplash.com/photo-1580519542014-27034431948d?q=80&w=600&auto=format&fit=crop',
        sourceName: 'Global Finance Mock',
        publishedAt: DateTime.now().subtract(const Duration(hours: 12)),
      ),
    ];
  }
}
