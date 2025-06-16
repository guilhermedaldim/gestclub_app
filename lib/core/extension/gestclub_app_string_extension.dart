extension GestClubAppStringExtension on String {
  String get initials {
    final parts = trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();

    if (parts.isEmpty) return '?';

    if (parts.length == 1) return parts.first[0].toUpperCase();

    return '${parts.first[0].toUpperCase()}${parts.last[0].toUpperCase()}';
  }
}
