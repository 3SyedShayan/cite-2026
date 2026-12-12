part of '../configs.dart';

/// Unified cursor-based pagination container for list state across features.
class PaginatedList<T> extends Equatable {
  final List<T> items;
  final bool hasMore;
  final DocumentSnapshot? cursor;
  final bool isLoadingMore;
  final int? totalCount;

  const PaginatedList({
    this.items = const [],
    this.hasMore = true,
    this.cursor,
    this.isLoadingMore = false,
    this.totalCount,
  });

  const PaginatedList.def()
      : items = const [],
        hasMore = true,
        cursor = null,
        isLoadingMore = false,
        totalCount = null;

  bool get isEmpty => items.isEmpty;
  bool get isNotEmpty => items.isNotEmpty;
  int get length => items.length;

  PaginatedList<T> copyWith({
    List<T>? items,
    bool? hasMore,
    DocumentSnapshot? cursor,
    bool clearCursor = false,
    bool? isLoadingMore,
    int? totalCount,
  }) {
    return PaginatedList<T>(
      items: items ?? this.items,
      hasMore: hasMore ?? this.hasMore,
      cursor: clearCursor ? null : (cursor ?? this.cursor),
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      totalCount: totalCount ?? this.totalCount,
    );
  }

  /// Appends newly fetched page items while preserving immutability.
  PaginatedList<T> withAppended({
    required List<T> newItems,
    DocumentSnapshot? nextCursor,
    required bool hasMore,
  }) {
    return copyWith(
      items: [...items, ...newItems],
      cursor: nextCursor,
      hasMore: hasMore,
      isLoadingMore: false,
    );
  }

  PaginatedList<T> toLoadingMore() => copyWith(isLoadingMore: true);
  PaginatedList<T> toFailedMore() => copyWith(isLoadingMore: false);

  @override
  List<Object?> get props => [items, hasMore, cursor, isLoadingMore, totalCount];
}
