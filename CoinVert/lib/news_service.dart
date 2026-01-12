import 'news_model.dart';

class NewsService {
  Future<List<NewsArticle>> getLatestNews() async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    return [
      NewsArticle(
        title: "Dollar Strengthens Ahead of Fed Meeting",
        summary: "The US Dollar index rose 0.5% as markets anticipate a hawkish stance from the Federal Reserve in the upcoming policy meeting.",
        source: "Financial Times",
        imageUrl: "https://images.unsplash.com/photo-1611974765270-ca1258634369?auto=format&fit=crop&q=80&w=300&h=200",
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        url: "https://example.com/news/1",
      ),
      NewsArticle(
        title: "Euro Dips Amidst Energy Concerns",
        summary: "European markets are facing headwinds as energy prices surge, putting downward pressure on the Euro against major peers.",
        source: "Bloomberg",
        imageUrl: "https://images.unsplash.com/photo-1621261260031-ac0f90da4327?auto=format&fit=crop&q=80&w=300&h=200",
        timestamp: DateTime.now().subtract(const Duration(hours: 5)),
        url: "https://example.com/news/2",
      ),
      NewsArticle(
        title: "Crypto Markets Show Signs of Recovery",
        summary: "Bitcoin and Ethereum have posted gains for the third consecutive day, signaling a potential reversal in the bearish trend.",
        source: "CoinDesk",
        imageUrl: "https://images.unsplash.com/photo-1518546305927-5a555bb7020d?auto=format&fit=crop&q=80&w=300&h=200",
        timestamp: DateTime.now().subtract(const Duration(hours: 8)),
        url: "https://example.com/news/3",
      ),
      NewsArticle(
        title: "Yen Stabilizes After Central Bank Intervention",
        summary: "The Bank of Japan's recent intervention has helped stabilize the Yen, though analysts remain cautious about long-term prospects.",
        source: "Reuters",
        imageUrl: "https://images.unsplash.com/photo-1526304640152-d4619684e484?auto=format&fit=crop&q=80&w=300&h=200",
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
        url: "https://example.com/news/4",
      ),
      NewsArticle(
        title: "Gold Prices Hit All-Time High",
        summary: "Safe-haven demand has pushed gold prices to record levels as geopolitical tensions continue to escalate.",
        source: "CNBC",
        imageUrl: "https://images.unsplash.com/photo-1610375461490-67a3386e9ec0?auto=format&fit=crop&q=80&w=300&h=200",
        timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 4)),
        url: "https://example.com/news/5",
      ),
    ];
  }
}
