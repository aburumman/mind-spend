import '../models/impulse_item.dart';
import '../models/transaction_item.dart';

/// Parsed temptation extracted from an OS Share Sheet payload or deep link.
class ParsedShareTemptation {
  const ParsedShareTemptation({
    required this.title,
    required this.priceCents,
    required this.inferredTrigger,
    this.sourceUrl,
  });

  final String title;
  final int priceCents;
  final EmotionalTrigger inferredTrigger;
  final String? sourceUrl;
}

/// Parsed Vault Buddy vote delivered via App Clip / Universal Link / Deep Link.
class ParsedBuddyVoteLink {
  const ParsedBuddyVoteLink({required this.itemId, required this.vote});

  final String itemId;
  final BuddyVote vote;
}

/// Pure-Dart parser extracting product titles, dollar prices, and URLs from
/// Amazon, TikTok Shop, Safari/Chrome shares, and `mindspend://` deep links.
class ShareIntentParser {
  const ShareIntentParser();

  static final RegExp _urlRegex = RegExp(
    r'https?://[^\s]+',
    caseSensitive: false,
  );

  static final RegExp _priceRegex = RegExp(
    r'(?:\$|USD\s?)(\d{1,5}(?:,\d{3})*(?:\.\d{1,2})?)',
    caseSensitive: false,
  );

  /// Parses raw text shared via the OS Share Sheet (e.g. from Amazon or TikTok).
  ParsedShareTemptation parseSharedText(
    String rawText, {
    int fallbackPriceCents = 4500,
  }) {
    final trimmed = rawText.trim();
    final urlMatch = _urlRegex.firstMatch(trimmed);
    final url = urlMatch?.group(0);

    final priceMatch = _priceRegex.firstMatch(trimmed);
    var priceCents = fallbackPriceCents;
    if (priceMatch != null) {
      final rawNumber = priceMatch.group(1)!.replaceAll(',', '');
      final dollars = double.tryParse(rawNumber);
      if (dollars != null && dollars > 0) {
        priceCents = (dollars * 100).round();
      }
    }

    // Remove URL and price tokens to isolate a clean product title.
    var cleaned = trimmed;
    if (url != null) {
      cleaned = cleaned.replaceAll(url, '');
    }
    if (priceMatch != null) {
      cleaned = cleaned.replaceAll(priceMatch.group(0)!, '');
    }
    cleaned = cleaned
        .replaceAll(
          RegExp(r'^(Check out|Look at|Shared from)\s+', caseSensitive: false),
          '',
        )
        .replaceAll(RegExp(r'\s+[-|•:]\s*$'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    final title = cleaned.isNotEmpty
        ? _truncateTitle(cleaned)
        : _titleFromUrl(url) ?? 'Shared Online Temptation';

    final trigger = _inferTrigger(url: url, text: trimmed);

    return ParsedShareTemptation(
      title: title,
      priceCents: priceCents,
      inferredTrigger: trigger,
      sourceUrl: url,
    );
  }

  /// Parses `mindspend://vault?title=...&price=...&url=...` deep links.
  ParsedShareTemptation? parseVaultDeepLink(Uri uri) {
    final isVault = uri.host == 'vault' || uri.pathSegments.contains('vault');
    if (!isVault) return null;

    final title = uri.queryParameters['title']?.trim();
    final priceRaw = uri.queryParameters['price']?.trim();
    final url = uri.queryParameters['url']?.trim();

    var priceCents = 4500;
    if (priceRaw != null) {
      final dollars = double.tryParse(priceRaw);
      if (dollars != null && dollars > 0) {
        priceCents = (dollars * 100).round();
      }
    }

    return ParsedShareTemptation(
      title: (title != null && title.isNotEmpty)
          ? _truncateTitle(title)
          : (_titleFromUrl(url) ?? 'Shared Online Temptation'),
      priceCents: priceCents,
      inferredTrigger: _inferTrigger(url: url, text: title ?? ''),
      sourceUrl: url,
    );
  }

  /// Parses `mindspend://buddy-vote?itemId=...&vote=talkOutOfIt|worthIt`.
  ParsedBuddyVoteLink? parseBuddyVoteDeepLink(Uri uri) {
    final isVote =
        uri.host == 'buddy-vote' || uri.pathSegments.contains('buddy-vote');
    if (!isVote) return null;

    final itemId = uri.queryParameters['itemId']?.trim();
    final voteRaw = uri.queryParameters['vote']?.trim();
    if (itemId == null || itemId.isEmpty || voteRaw == null) return null;

    final vote = BuddyVote.values.firstWhere(
      (BuddyVote v) => v.name == voteRaw,
      orElse: () => BuddyVote.none,
    );
    if (vote == BuddyVote.none) return null;

    return ParsedBuddyVoteLink(itemId: itemId, vote: vote);
  }

  static String _truncateTitle(String value) {
    if (value.length <= 64) return value;
    return '${value.substring(0, 61).trim()}...';
  }

  static String? _titleFromUrl(String? rawUrl) {
    if (rawUrl == null || rawUrl.isEmpty) return null;
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) return null;
    final host = uri.host.toLowerCase();
    if (host.contains('amazon')) return 'Amazon Item';
    if (host.contains('tiktok')) return 'TikTok Shop Find';
    if (host.contains('nike')) return 'Nike Drop';
    if (host.contains('target')) return 'Target Cart Item';
    if (host.contains('sephora')) return 'Sephora Treat';
    return host.isNotEmpty ? 'Item from $host' : null;
  }

  static EmotionalTrigger _inferTrigger({
    required String? url,
    required String text,
  }) {
    final combined = '${url ?? ''} $text'.toLowerCase();
    if (combined.contains('sale') ||
        combined.contains('% off') ||
        combined.contains('limited')) {
      return EmotionalTrigger.saleFomo;
    }
    if (combined.contains('doordash') ||
        combined.contains('ubereats') ||
        combined.contains('grubhub')) {
      return EmotionalTrigger.convenience;
    }
    return EmotionalTrigger.lateNightScroll;
  }
}
