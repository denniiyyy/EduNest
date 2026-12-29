// Accept only complete web links, for example https://openlibrary.org
bool isValidWebLink(String text) {
  final link = text.trim();
  if (link.contains(RegExp(r'\s'))) return false;
  final uri = Uri.tryParse(link);
  if (uri == null) return false;
  final isWeb = uri.scheme == 'http' || uri.scheme == 'https';
  return isWeb && uri.host.contains('.');
}
