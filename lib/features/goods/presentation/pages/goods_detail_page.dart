import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/agent_header.dart';
import '../../../../core/widgets/alert_banner.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/widgets/big_button.dart';
import '../../../../core/widgets/cell_row.dart';
import '../../../../core/widgets/grouped_card.dart';
import '../../../../core/widgets/hero_card.dart';
import '../../../../core/widgets/initials_avatar.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../agent_shell/domain/bloc/agent_shell_bloc.dart';
import '../../../agent_shell/presentation/widgets/account_sheet.dart';
import '../../../auth/domain/bloc/auth_bloc.dart';
import '../../../operations/domain/bloc/operations_bloc.dart';
import '../../data/models/goods_model.dart';
import '../../data/repositories/goods_repository.dart';
import '../../domain/bloc/goods_bloc.dart';
import '../widgets/goods_position_section.dart';
import '../widgets/photo_preview_box.dart';
import 'goods_camera_page.dart';

/// Poste Marchandises — Fiche détail d'une marchandise.
class GoodsDetailPage extends StatefulWidget {
  final String goodsId;

  const GoodsDetailPage({super.key, required this.goodsId});

  @override
  State<GoodsDetailPage> createState() => _GoodsDetailPageState();
}

class _GoodsDetailPageState extends State<GoodsDetailPage> {
  String? _posMode;
  bool _isLocating = false;

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _handleRecordGps(String goodsId) async {
    if (_isLocating) return;
    setState(() => _isLocating = true);

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showSnack('goods.gps_disabled'.tr());
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _showSnack('goods.gps_denied'.tr());
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      if (!mounted) return;

      final now = DateTime.now();
      final point = GpsPoint(
        lat: position.latitude.toStringAsFixed(5),
        lon: position.longitude.toStringAsFixed(5),
        accuracyMeters: position.accuracy.round(),
        recordedAtMinutes: now.hour * 60 + now.minute,
      );

      context.read<GoodsBloc>().add(GoodsGpsRecorded(goodsId, point: point));
      context
          .read<AgentShellBloc>()
          .add(const AgentShellOfflineActionQueued());
    } catch (_) {
      _showSnack('goods.gps_error'.tr());
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  Future<void> _handleTakePhoto(String goodsId) async {
    try {
      final path = await Navigator.of(context).push<String>(
        MaterialPageRoute(builder: (_) => const GoodsCameraPage()),
      );
      if (path == null || path.isEmpty || !mounted) return;

      final now = DateTime.now();
      context.read<GoodsBloc>().add(
            GoodsPhotoAttached(
              goodsId,
              photoPath: path,
              recordedAtMinutes: now.hour * 60 + now.minute,
            ),
          );
    } catch (_) {
      _showSnack('goods.camera_error'.tr());
    }
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    final goodsRepo = context.read<GoodsRepository>();

    return BlocBuilder<GoodsBloc, GoodsState>(
      builder: (context, goodsState) {
        final g = goodsState.findById(widget.goodsId);
        if (g == null) {
          return const Scaffold(backgroundColor: AppColors.background);
        }

        final terminal = goodsRepo.terminalById(
          g.terminalId,
          fallbackName: g.terminalName,
        );
        final activePosMode = _posMode ?? terminal.defaultPosMode;
        final zones = goodsRepo.zonesForTerminal(g.terminalId);
        final linkedRdvs = context
            .watch<OperationsBloc>()
            .state
            .rdvs
            .where((r) => r.goodsId == g.id)
            .toList();
        final shellState = context.watch<AgentShellBloc>().state;
        final authState = context.watch<AuthBloc>().state;
        final user = authState is AuthAuthenticated ? authState.user : null;
        final loggedSince = authState is AuthAuthenticated
            ? authState.loggedSinceMinutes
            : AppConstants.defaultStartMinutes;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Column(
              children: [
                AgentHeader(
                  title: 'goods.detail_title'.tr(),
                  subtitle: user != null ? '${user.name}, ${user.site}' : '',
                  leading: InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(AppConstants.spacingSm),
                    child: const SizedBox(
                      width: 32,
                      height: 32,
                      child: Center(
                        child: AppSvgIcon(
                          AppConstants.icBack,
                          size: 22,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () => context
                            .read<AgentShellBloc>()
                            .add(const AgentShellOfflineToggled()),
                        child: StatusChip(
                          label: shellState.offline
                              ? 'common.offline_queue'.tr(namedArgs: {
                                  'count': '${shellState.offlineQueueCount}',
                                })
                              : 'common.online'.tr(),
                          tone: shellState.offline
                              ? ChipTone.grey
                              : ChipTone.green,
                        ),
                      ),
                      if (user != null) ...[
                        const SizedBox(width: AppConstants.spacingSm),
                        InitialsAvatar(
                          initials: user.initials,
                          onTap: () => showAgentAccountSheet(
                            context,
                            user: user,
                            loggedSinceMinutes: loggedSince,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppConstants.spacingLg,
                      AppConstants.spacingXs,
                      AppConstants.spacingLg,
                      AppConstants.spacingXl,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (shellState.offline)
                          AlertBanner(
                            tone: BannerTone.warn,
                            svgIconPath: AppConstants.icWifiOff,
                            text: 'common.offline_banner'.tr(),
                          ),
                        HeroCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                g.kind.toUpperCase(),
                                style: AppTextStyles.heroLabel,
                              ),
                              const SizedBox(height: 2),
                              Text(g.number, style: AppTextStyles.heroTitle),
                              const SizedBox(height: 2),
                              Text(
                                g.navire.isNotEmpty
                                    ? '${g.bl}, ${g.navire}'
                                    : g.bl,
                                style: AppTextStyles.smallMuted,
                              ),
                              const SizedBox(height: AppConstants.spacingSm),
                              Wrap(
                                spacing: AppConstants.spacingSm,
                                runSpacing: 6,
                                children: [
                                  StatusChip.fromGoodsStatus(
                                    g.status,
                                    detail: true,
                                  ),
                                  if (g.dangereux)
                                    StatusChip(
                                      label: 'goods.dangerous'.tr(),
                                      tone: ChipTone.red,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        GroupedCard(
                          children: [
                            CellKV(
                              label: 'goods.terminal'.tr(),
                              value: terminal.name,
                            ),
                            CellKV(label: 'goods.company'.tr(), value: g.cie),
                            CellKV(
                              label: 'goods.size_type'.tr(),
                              value: g.size.isNotEmpty
                                  ? 'goods.feet'.tr(namedArgs: {
                                      'size': g.size,
                                      'type': g.ctype,
                                    })
                                  : g.ctype,
                            ),
                            CellKV(
                              label: 'goods.weight'.tr(),
                              value:
                                  '${Formatters.formatFrenchNumber(g.poids)} t',
                            ),
                            CellKV(label: 'goods.seal'.tr(), value: g.plomb),
                          ],
                        ),
                        GoodsPositionSection(
                          goods: g,
                          posMode: activePosMode,
                          zones: zones,
                          isLocating: _isLocating,
                          onModeChanged: (m) => setState(() => _posMode = m),
                          onZoneSelected: (zoneId) {
                            context.read<GoodsBloc>().add(
                                  GoodsZoneUpdated(
                                    goodsId: g.id,
                                    zoneId: zoneId,
                                  ),
                                );
                            context
                                .read<AgentShellBloc>()
                                .add(const AgentShellOfflineActionQueued());
                          },
                          onRecordGps: () => _handleRecordGps(g.id),
                        ),
                        GroupTitle('goods.preparation'.tr()),
                        if (g.status == GoodsStatus.attente)
                          BigButton(
                            label: 'goods.mark_ready'.tr(),
                            svgIconPath: AppConstants.icCheck,
                            variant: BigButtonVariant.primary,
                            onPressed: () {
                              context.read<GoodsBloc>().add(
                                    GoodsStatusUpdated(
                                      goodsId: g.id,
                                      status: GoodsStatus.prete,
                                    ),
                                  );
                              context
                                  .read<AgentShellBloc>()
                                  .add(const AgentShellOfflineActionQueued());
                            },
                          )
                        else if (g.status == GoodsStatus.prete)
                          BigButton(
                            label: 'goods.mark_pending'.tr(),
                            variant: BigButtonVariant.secondary,
                            onPressed: () {
                              context.read<GoodsBloc>().add(
                                    GoodsStatusUpdated(
                                      goodsId: g.id,
                                      status: GoodsStatus.attente,
                                    ),
                                  );
                              context
                                  .read<AgentShellBloc>()
                                  .add(const AgentShellOfflineActionQueued());
                            },
                          ),
                        GroupTitle('goods.photo_section'.tr()),
                        if (g.photoAtMinutes != null)
                          PhotoPreviewBox(
                            label: 'goods.photo_attached_at'.tr(namedArgs: {
                              'time': Formatters.formatHhMm(g.photoAtMinutes!),
                            }),
                            photoPath: g.photoPath,
                            onRetake: () => _handleTakePhoto(g.id),
                          )
                        else
                          BigButton(
                            label: 'goods.take_photo'.tr(),
                            svgIconPath: AppConstants.icCamera,
                            variant: BigButtonVariant.secondary,
                            onPressed: () => _handleTakePhoto(g.id),
                          ),
                        if (linkedRdvs.isNotEmpty) ...[
                          GroupTitle('goods.linked_rdvs'.tr()),
                          GroupedCard(
                            children: linkedRdvs.map((r) {
                              return CellRow(
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${r.id}, ${Formatters.formatHhMm(r.slotMinutes)}',
                                            style: AppTextStyles.cellTitle,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${r.truckPlate}, ${r.driverName}',
                                            style: AppTextStyles.cellSubtitle,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(
                                        width: AppConstants.spacingSm),
                                    StatusChip.fromRdvStatus(r.status),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
