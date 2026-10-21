/// Generic paginated envelope response matching backend PageEnvelope<T>.
class PageEnvelope<T> {
  final List<T> content;
  final int pageNumber;
  final int pageSize;
  final int totalElements;
  final int totalPages;
  final bool isLast;

  const PageEnvelope({
    required this.content,
    required this.pageNumber,
    required this.pageSize,
    required this.totalElements,
    required this.totalPages,
    required this.isLast,
  });

  factory PageEnvelope.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> itemJson) fromItemJson,
  ) {
    final rawList = json['content'] as List<dynamic>? ?? [];
    final content = rawList
        .whereType<Map<String, dynamic>>()
        .map((item) => fromItemJson(item))
        .toList();

    return PageEnvelope<T>(
      content: content,
      pageNumber: (json['pageNumber'] as num?)?.toInt() ?? 0,
      pageSize: (json['pageSize'] as num?)?.toInt() ?? 20,
      totalElements: (json['totalElements'] as num?)?.toInt() ?? 0,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 1,
      isLast: json['isLast'] as bool? ?? (content.isEmpty || json['isLast'] == true),
    );
  }

  bool get isEmpty => content.isEmpty;
  bool get isNotEmpty => content.isNotEmpty;
  bool get hasNextPage => !isLast && (pageNumber + 1 < totalPages);
}
