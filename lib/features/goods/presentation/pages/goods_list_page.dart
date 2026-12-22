import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/grouped_card.dart';
import '../../../../core/widgets/hero_card.dart';
import '../../../../core/widgets/mobile_input.dart';
import '../../../operations/data/models/rdv_model.dart';
import '../../../operations/domain/bloc/operations_bloc.dart';
import '../../data/models/goods_model.dart';
import '../../data/repositories/goods_repository.dart';
import '../../domain/bloc/goods_bloc.dart';
import '../widgets/goods_list_tile.dart';
import 'goods_detail_page.dart';

/// Poste Marchandises — Liste filtrable par conteneur, BL ou rendez-vous.
class GoodsListPage extends StatefulWidget {
  const GoodsListPage({super.key});

  @override
  State<GoodsListPage> createState() => _GoodsListPageState();
}

class _GoodsListPageState extends State<GoodsListPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildGroup(
    BuildContext context, {
    required String title,
    required List<GoodsModel> items,
    required List<RdvModel> rdvs,
    required GoodsRepository repo,
  }) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GroupTitle('$title (${items.length})'),
        GroupedCard(
          children: items.map((g) {
            RdvModel? activeRdv;
            for (final r in rdvs) {
              if (r.goodsId == g.id && r.status.isActive) {
                activeRdv = r;
                break;
              }
            }
            final place = repo.describePlace(g);
            final subtitle = activeRdv != null
                ? '$place, ${activeRdv.id} à ${Formatters.formatHhMm(activeRdv.slotMinutes)}'
                : place;

            return GoodsListTile(
              goods: g,
              subtitle: subtitle,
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
        final rdvs = context.watch<OperationsBloc>().state.rdvs;
        final query = goodsState.searchQuery.trim().toLowerCase();

        final filtered = query.isEmpty
            ? goodsState.items
            : goodsState.items.where((g) {
                final rdvIds = rdvs
                    .where((r) => r.goodsId == g.id)
                    .map((r) => r.id)
                    .join(' ');
                return '${g.number} ${g.bl} $rdvIds'
                    .toLowerCase()
                    .contains(query);
              }).toList();

        final attente =
            filtered.where((g) => g.status == GoodsStatus.attente).toList();
        final prete =
            filtered.where((g) => g.status == GoodsStatus.prete).toList();
        final enlevee =
            filtered.where((g) => g.status == GoodsStatus.enlevee).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MobileInput(
              controller: _searchController,
              placeholder: 'goods.search_placeholder'.tr(),
              onChanged: (v) =>
                  context.read<GoodsBloc>().add(GoodsSearchChanged(v)),
            ),
            if (filtered.isEmpty)
              HeroCard(
                child: Text(
                  'goods.no_results'.tr(),
                  style: AppTextStyles.mSub,
                ),
              )
            else ...[
              _buildGroup(
                context,
                title: 'goods.group_pending'.tr(),
                items: attente,
                rdvs: rdvs,
                repo: goodsRepo,
              ),
              _buildGroup(
                context,
                title: 'goods.group_ready'.tr(),
                items: prete,
                rdvs: rdvs,
                repo: goodsRepo,
              ),
              _buildGroup(
                context,
                title: 'goods.group_picked'.tr(),
                items: enlevee,
                rdvs: rdvs,
                repo: goodsRepo,
              ),
            ],
          ],
        );
      },
    );
  }
}
