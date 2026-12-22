import '../models/goods_model.dart';

/// Repository des marchandises, terminaux et zones de stockage.
class GoodsRepository {
  GoodsRepository() : _items = _seedGoods();

  final List<GoodsModel> _items;

  final List<TerminalInfo> terminals = const [
    TerminalInfo(
      id: 'TAC',
      name: 'Terminal à conteneurs',
      operatorName: 'DP World Dakar',
      defaultPosMode: 'zone',
    ),
    TerminalInfo(
      id: 'TR',
      name: 'Terminal roulier',
      operatorName: 'Dakar Terminal',
      defaultPosMode: 'gps',
    ),
  ];

  final List<GoodsZone> goodsZones = const [
    GoodsZone(id: 'A1', terminalId: 'TAC', name: 'Bloc A1'),
    GoodsZone(id: 'A2', terminalId: 'TAC', name: 'Bloc A2'),
    GoodsZone(id: 'A3', terminalId: 'TAC', name: 'Bloc A3'),
    GoodsZone(id: 'B1', terminalId: 'TAC', name: 'Bloc B1'),
    GoodsZone(id: 'B2', terminalId: 'TAC', name: 'Bloc B2'),
    GoodsZone(id: 'RF', terminalId: 'TAC', name: 'Aire frigorifique'),
    GoodsZone(id: 'VD', terminalId: 'TAC', name: 'Aire des vides'),
    GoodsZone(id: 'R1', terminalId: 'TR', name: 'Parc R1'),
    GoodsZone(id: 'R2', terminalId: 'TR', name: 'Parc R2'),
  ];

  static List<GoodsModel> _seedGoods() => [
        const GoodsModel(
          id: 'G1',
          kind: 'Conteneur',
          number: 'MSCU 482913-6',
          size: '40',
          ctype: 'Sec',
          plomb: 'PL486419',
          bl: 'MEDU 41829507',
          navire: 'MSC Tamara',
          cie: 'MSC',
          poids: 24.6,
          terminalId: 'TAC',
          zoneId: 'A2',
          status: GoodsStatus.prete,
        ),
        const GoodsModel(
          id: 'G2',
          kind: 'Conteneur',
          number: 'CMAU 771204-3',
          size: '40',
          ctype: 'Sec',
          plomb: 'PL486550',
          bl: 'CMDU 77015234',
          navire: 'CMA CGM Kribi',
          cie: 'CMA CGM',
          poids: 27.1,
          terminalId: 'TAC',
          zoneId: 'B1',
          status: GoodsStatus.prete,
        ),
        const GoodsModel(
          id: 'G3',
          kind: 'Conteneur',
          number: 'MAEU 610448-1',
          size: '20',
          ctype: 'Sec',
          plomb: 'PL486681',
          bl: 'MAEU 23991048',
          navire: 'Maersk Dakar',
          cie: 'Maersk',
          poids: 18.3,
          terminalId: 'TAC',
          zoneId: 'A1',
          status: GoodsStatus.prete,
        ),
        const GoodsModel(
          id: 'G5',
          kind: 'Conteneur',
          number: 'MSCU 330671-9',
          size: '40',
          ctype: 'Sec',
          plomb: 'PL486943',
          bl: 'MEDU 41760215',
          navire: 'MSC Tamara',
          cie: 'MSC',
          poids: 26.0,
          terminalId: 'TAC',
          zoneId: 'A3',
          status: GoodsStatus.prete,
        ),
        const GoodsModel(
          id: 'G6',
          kind: 'Conteneur',
          number: 'HLXU 205566-2',
          size: '40',
          ctype: 'Frigorifique',
          plomb: 'PL487074',
          bl: 'HLCU 55120397',
          navire: 'Hapag Express',
          cie: 'Hapag-Lloyd',
          poids: 22.4,
          terminalId: 'TAC',
          zoneId: 'RF',
          status: GoodsStatus.prete,
        ),
        const GoodsModel(
          id: 'G8',
          kind: 'Conteneur',
          number: 'CMAU 518392-0',
          size: '40',
          ctype: 'Sec',
          plomb: 'PL487336',
          bl: 'CMDU 77102288',
          navire: 'CMA CGM Kribi',
          cie: 'CMA CGM',
          poids: 25.7,
          terminalId: 'TAC',
          zoneId: 'B2',
          status: GoodsStatus.prete,
          dangereux: true,
        ),
        const GoodsModel(
          id: 'G9',
          kind: 'Véhicules',
          number: 'Lot de 6 véhicules',
          size: '',
          ctype: 'Roulant',
          plomb: 'PL487467',
          bl: 'GRIM 2026-3381',
          navire: 'Grande Dakar',
          cie: 'Grimaldi',
          poids: 9.8,
          terminalId: 'TR',
          zoneId: 'R1',
          status: GoodsStatus.prete,
        ),
        const GoodsModel(
          id: 'GA',
          kind: 'Conteneur',
          number: 'MAEU 702215-5',
          size: '40',
          ctype: 'Sec',
          plomb: 'PL488515',
          bl: 'MAEU 24007731',
          navire: 'Maersk Dakar',
          cie: 'Maersk',
          poids: 23.9,
          terminalId: 'TAC',
          zoneId: 'A2',
          status: GoodsStatus.attente,
        ),
        const GoodsModel(
          id: 'GD',
          kind: 'Conteneur',
          number: 'MSCU 119054-4',
          size: '20',
          ctype: 'Sec',
          plomb: 'PL488908',
          bl: 'MEDU 41552870',
          navire: 'MSC Tamara',
          cie: 'MSC',
          poids: 14.2,
          terminalId: 'TAC',
          zoneId: 'A1',
          status: GoodsStatus.enlevee,
        ),
        const GoodsModel(
          id: 'GF',
          kind: 'Conteneur',
          number: 'CMAU 640187-2',
          size: '40',
          ctype: 'Sec',
          plomb: 'PL489170',
          bl: 'CMDU 77155410',
          navire: 'CMA CGM Kribi',
          cie: 'CMA CGM',
          poids: 26.8,
          terminalId: 'TAC',
          zoneId: 'B1',
          status: GoodsStatus.attente,
        ),
        const GoodsModel(
          id: 'GG',
          kind: 'Conteneur',
          number: 'HLXU 330918-7',
          size: '40',
          ctype: 'Sec',
          plomb: 'PL489301',
          bl: 'HLCU 55187733',
          navire: 'Hapag Express',
          cie: 'Hapag-Lloyd',
          poids: 21.0,
          terminalId: 'TAC',
          zoneId: null,
          status: GoodsStatus.attente,
        ),
      ];

  List<GoodsModel> getAll() => List.unmodifiable(_items);

  GoodsModel? getById(String? id) {
    if (id == null) return null;
    for (final g in _items) {
      if (g.id == id) return g;
    }
    return null;
  }

  TerminalInfo terminalById(String id) =>
      terminals.firstWhere((t) => t.id == id, orElse: () => terminals.first);

  List<GoodsZone> zonesForTerminal(String terminalId) =>
      goodsZones.where((z) => z.terminalId == terminalId).toList();

  String describePlace(GoodsModel? g) {
    if (g == null) return 'Position non renseignée';
    if (g.zoneId != null) {
      final zn = goodsZones.firstWhere(
        (z) => z.id == g.zoneId,
        orElse: () =>
            GoodsZone(id: g.zoneId!, terminalId: g.terminalId, name: g.zoneId!),
      );
      return '${zn.name}${g.gps != null ? ' (point GPS)' : ''}';
    }
    if (g.gps != null) {
      return 'Point GPS ${g.gps!.lat}, ${g.gps!.lon}';
    }
    return 'Position non renseignée';
  }

  GoodsModel updateZone(String goodsId, String zoneId) {
    final idx = _items.indexWhere((g) => g.id == goodsId);
    final updated = _items[idx].copyWith(zoneId: zoneId);
    _items[idx] = updated;
    return updated;
  }

  GoodsModel recordGps(
    String goodsId, {
    GpsPoint? point,
    int? nowMinutes,
  }) {
    final idx = _items.indexWhere((g) => g.id == goodsId);
    final now = DateTime.now();
    final mins = nowMinutes ?? (now.hour * 60 + now.minute);
    final k = goodsId.codeUnitAt(goodsId.length - 1) % 10;
    final resolvedPoint = point ??
        GpsPoint(
          lat: (14.6801 + k * 0.00037).toStringAsFixed(5),
          lon: (-17.4262 - k * 0.00041).toStringAsFixed(5),
          accuracyMeters: 4 + (k % 5),
          recordedAtMinutes: mins,
        );
    final updated = _items[idx].copyWith(gps: resolvedPoint);
    _items[idx] = updated;
    return updated;
  }

  GoodsModel updateStatus(String goodsId, GoodsStatus status) {
    final idx = _items.indexWhere((g) => g.id == goodsId);
    final updated = _items[idx].copyWith(status: status);
    _items[idx] = updated;
    return updated;
  }

  GoodsModel attachPhoto(
    String goodsId, {
    String? photoPath,
    int? nowMinutes,
  }) {
    final idx = _items.indexWhere((g) => g.id == goodsId);
    final now = DateTime.now();
    final mins = nowMinutes ?? (now.hour * 60 + now.minute);
    final updated = _items[idx].copyWith(
      photoAtMinutes: mins,
      photoPath: photoPath,
    );
    _items[idx] = updated;
    return updated;
  }
}
