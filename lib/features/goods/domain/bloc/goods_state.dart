part of 'goods_bloc.dart';

class GoodsState extends Equatable {
  final List<GoodsModel> items;
  final String searchQuery;

  const GoodsState({
    required this.items,
    this.searchQuery = '',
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
    String? searchQuery,
  }) {
    return GoodsState(
      items: items ?? this.items,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [items, searchQuery];
}
