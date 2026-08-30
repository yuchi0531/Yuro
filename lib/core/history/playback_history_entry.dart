class PlaybackHistoryEntry {
  final int workId;
  final String title;
  final String sourceId;
  final String coverUrl;
  final int positionMs;
  final String playedAt; // ISO8601

  const PlaybackHistoryEntry({
    required this.workId,
    required this.title,
    this.sourceId = '',
    this.coverUrl = '',
    this.positionMs = 0,
    required this.playedAt,
  });

  factory PlaybackHistoryEntry.fromJson(Map<String, dynamic> json) {
    return PlaybackHistoryEntry(
      workId: (json['workId'] as num).toInt(),
      title: json['title'] as String? ?? '',
      sourceId: json['sourceId'] as String? ?? '',
      coverUrl: json['coverUrl'] as String? ?? '',
      positionMs: (json['positionMs'] as num?)?.toInt() ?? 0,
      playedAt: json['playedAt'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'workId': workId,
        'title': title,
        'sourceId': sourceId,
        'coverUrl': coverUrl,
        'positionMs': positionMs,
        'playedAt': playedAt,
      };
}
