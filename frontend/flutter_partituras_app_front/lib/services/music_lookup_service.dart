import 'dart:convert';
import 'package:http/http.dart' as http;

class MusicLookupResult {
  final Uri artworkUrl;
  final String? albumName;
  final String? artistName;

  MusicLookupResult({required this.artworkUrl, this.albumName, this.artistName});
}

/// Lightweight client for fetching album artwork by title/artist using public APIs.
/// Starts with iTunes (no auth). Could be extended with MusicBrainz fallback.
class MusicLookupService {
  /// Returns the first matching artwork and optional album/artist info or null if not found.
  static Future<MusicLookupResult?> fetchByTitleArtist({
    required String title,
    required String artist,
  }) async {
    final term = Uri.encodeQueryComponent('$artist $title');
    final url = Uri.parse('https://itunes.apple.com/search?term=$term&entity=song&limit=1');
    final res = await http.get(url);
    if (res.statusCode != 200) return null;

    final data = jsonDecode(res.body);
    if (data is! Map || (data['resultCount'] ?? 0) == 0) return null;
    final first = (data['results'] as List).first as Map;

    final artwork100 = first['artworkUrl100'] as String?;
    if (artwork100 == null) return null;
    // Upscale to 512x512 when available
    final bigUrl = artwork100.replaceAll(RegExp(r'/\d+x\d+bb\.jpg'), '/512x512bb.jpg');
    final album = (first['collectionName'] as String?)?.trim();
    final artistName = (first['artistName'] as String?)?.trim();
    return MusicLookupResult(
      artworkUrl: Uri.parse(bigUrl),
      albumName: album,
      artistName: artistName,
    );
  }
}
