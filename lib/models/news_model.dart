class NewsArticle {
  final String title;
  final String description;
  final String source;
  final String url;
  final String? urlToImage;
  final String publishedAt;

  NewsArticle({
    required this.title,
    required this.description,
    required this.source,
    required this.url,
    this.urlToImage,
    required this.publishedAt,
  });

  factory NewsArticle.fromJson(Map<String, dynamic> json) {
    return NewsArticle(
      title: json['title'] ?? 'No title',
      description: json['description'] ?? 'No description',
      source: json['source']['name'] ?? 'Unknown',
      url: json['url'] ?? '',
      urlToImage: json['urlToImage'],
      publishedAt: json['publishedAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'source': source,
      'url': url,
      'urlToImage': urlToImage,
      'publishedAt': publishedAt,
    };
  }
}
