import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/widgets/cell_row.dart';
import '../../../../core/widgets/grouped_card.dart';
import '../../../../core/widgets/mobile_input.dart';
import '../../data/models/goods_model.dart';
import '../../data/repositories/goods_repository.dart';
import '../../domain/bloc/goods_bloc.dart';
import '../widgets/goods_list_tile.dart';
import 'goods_detail_page.dart';

/// Poste Marchandises — Recherche temps réel connectée à `GET /v1/agents/goods?q=...`.
class GoodsListPage extends StatefulWidget {
  const GoodsListPage({super.key});

  @override
  State<GoodsListPage> createState() => _GoodsListPageState();
}

class _GoodsListPageState extends State<GoodsListPage> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    final state = context.read<GoodsBloc>().state;
    if (state.items.isEmpty && !state.isLoading) {
      context.read<GoodsBloc>().add(const GoodsLoaded());
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      context.read<GoodsBloc>().add(GoodsSearchChanged(value));
    });
  }

  Widget _buildGroup(
    BuildContext context, {
    required String title,
    required String emptyMessage,
    required List<GoodsModel> items,
    required GoodsRepository repo,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GroupTitle('$title (${items.length})'),
        GroupedCard(
          children: items.isEmpty
              ? [
                  CellRow(
                    child: Text(
                      emptyMessage,
                      style: AppTextStyles.cellSubtitle,
                    ),
                  ),
                ]
              : items.map((g) {
                  final place = repo.describePlace(g);
                  return GoodsListTile(
                    goods: g,
                    subtitle: place,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => GoodsDetailPage(goodsId: g.id),
                        ),
                      );
                    },
                  );
                }).toList(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    final goodsRepo = context.read<GoodsRepository>();

    return BlocBuilder<GoodsBloc, GoodsState>(
      builder: (context, goodsState) {
        final items = goodsState.items;
        final attente =
            items.where((g) => g.status == GoodsStatus.attente).toList();
        final prete =
            items.where((g) => g.status == GoodsStatus.prete).toList();
        final enlevee = items
            .where((g) =>
                g.status == GoodsStatus.enlevee ||
                g.status == GoodsStatus.livree)
            .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MobileInput(
              controller: _searchController,
              placeholder: 'goods.search_placeholder'.tr(),
              onChanged: _onSearchChanged,
              onSubmitted: (v) =>
                  context.read<GoodsBloc>().add(GoodsSearchChanged(v)),
            ),
            if (goodsState.isLoading && items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.navy),
                ),
              )
            else ...[
              _buildGroup(
                context,
                title: 'goods.group_pending'.tr(),
                emptyMessage: 'goods.empty_pending'.tr(),
                items: attente,
                repo: goodsRepo,
              ),
              _buildGroup(
                context,
                title: 'goods.group_ready'.tr(),
                emptyMessage: 'goods.empty_ready'.tr(),
                items: prete,
                repo: goodsRepo,
              ),
              _buildGroup(
                context,
                title: 'goods.group_picked'.tr(),
                emptyMessage: 'goods.empty_picked'.tr(),
                items: enlevee,
                repo: goodsRepo,
              ),
            ],
          ],
        );
      },
    );
  }
}
