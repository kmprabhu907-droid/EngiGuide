import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class UrlLauncherService {
  // In-memory access log of opened resources
  static final List<Map<String, dynamic>> _accessLog = [];

  static List<Map<String, dynamic>> get accessLog => List.unmodifiable(_accessLog);

  /// Validates whether a URL is a syntactically valid HTTP/HTTPS web address
  static bool isValidWebUrl(String? urlString) {
    if (urlString == null) return false;
    final clean = urlString.trim();
    if (clean.isEmpty) return false;
    final uri = Uri.tryParse(clean);
    return uri != null && (uri.isScheme('http') || uri.isScheme('https')) && uri.host.isNotEmpty;
  }

  /// General URL launcher without context dependency
  static Future<bool> launchURL(String? urlString) async {
    if (!isValidWebUrl(urlString)) return false;
    try {
      final uri = Uri.parse(urlString!.trim());
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  /// Safely launches a resource in external browser or application
  static Future<bool> launchResource(
    BuildContext context,
    String? urlString, {
    String? resourceTitle,
    String? resourceId,
    String? userId,
  }) async {
    if (!isValidWebUrl(urlString)) {
      _showFallbackDialog(
        context,
        title: resourceTitle ?? 'Resource',
        urlString: urlString ?? '',
        errorMessage: 'The destination URL is missing or not properly configured.',
      );
      return false;
    }

    final uri = Uri.parse(urlString!.trim());

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (launched) {
        // Record resource access without completing courses
        _accessLog.add({
          'resourceId': resourceId ?? 'unknown',
          'userId': userId ?? 'guest',
          'url': urlString,
          'openedAt': DateTime.now().toIso8601String(),
        });
        return true;
      } else {
        if (context.mounted) {
          _showFallbackDialog(
            context,
            title: resourceTitle ?? 'Resource',
            urlString: urlString,
            errorMessage: 'Could not open external browser for this URL.',
          );
        }
        return false;
      }
    } catch (e) {
      debugPrint('UrlLauncherService error: $e');
      if (context.mounted) {
        _showFallbackDialog(
          context,
          title: resourceTitle ?? 'Resource',
          urlString: urlString,
          errorMessage: 'An unexpected system error occurred: $e',
        );
      }
      return false;
    }
  }

  static void _showFallbackDialog(
    BuildContext context, {
    required String title,
    required String urlString,
    required String errorMessage,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.error_outline_rounded, color: Colors.orange),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Unable to open this resource',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'EngiGuide could not launch "$title".',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            if (urlString.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: SelectableText(
                  urlString,
                  style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (urlString.isNotEmpty)
            TextButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: urlString));
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Resource URL copied to clipboard!')),
                );
              },
              icon: const Icon(Icons.copy_rounded, size: 16),
              label: const Text('Copy URL'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Dismiss'),
          ),
          if (isValidWebUrl(urlString))
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                launchResource(context, urlString, resourceTitle: title);
              },
              child: const Text('Try Again'),
            ),
        ],
      ),
    );
  }
}
