part of 'goods_bloc.dart';

class GoodsState extends Equatable {
  final List<GoodsModel> items;
  final List<GoodsZone> zones;
  final String searchQuery;
  final bool isLoading;
  final bool isUpdating;
  final String? error;

  const GoodsState({
    this.items = const [],
    this.zones = const [],
    this.searchQuery = '',
    this.isLoading = false,
    this.isUpdating = false,
    this.error,
  });

  int get pendingCount =>
      items.where((g) => g.status == GoodsStatus.attente).length;

  GoodsModel? findById(String id) {
    for (final g in items) {
      if (g.id == id) return g;
    }
    return null;
  }

  GoodsState copyWith({
    List<GoodsModel>? items,
    List<GoodsZone>? zones,
    String? searchQuery,
    bool? isLoading,
    bool? isUpdating,
    String? error,
    bool clearError = false,
  }) {
    return GoodsState(
      items: items ?? this.items,
      zones: zones ?? this.zones,
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
      isUpdating: isUpdating ?? this.isUpdating,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [
        items,
        zones,
        searchQuery,
        isLoading,
        isUpdating,
        error,
      ];
}
