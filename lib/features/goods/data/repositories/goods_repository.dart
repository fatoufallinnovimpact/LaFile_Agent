import 'dart:math';
import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/goods_model.dart';

/// Repository Marchandises connecté aux endpoints réels :
/// - `GET /v1/agents/references` (aires de stockage & terminaux)
/// - `GET /v1/agents/goods?q=...`
/// - `PATCH /v1/agents/goods/{id}`
/// - `POST /v1/agents/photos` (multipart/form-data)
class GoodsRepository {
  GoodsRepository({required this.apiClient});

  final ApiClient apiClient;
  final Random _random = Random();

  List<TerminalInfo> _terminals = const [];
  List<GoodsZone> _goodsZones = const [];
  List<GoodsModel> _items = const [];

  List<TerminalInfo> get terminals => _terminals;
  List<GoodsZone> get goodsZones => _goodsZones;

  String _generateIdempotencyKey() {
    final ts = DateTime.now().microsecondsSinceEpoch;
    final rand = _random.nextInt(999999).toString().padLeft(6, '0');
    return 'photo-$ts-$rand';
  }

  /// Charge les aires de stockage et terminaux depuis `GET /v1/agents/references`.
  Future<void> fetchReferences() async {
    final data = await apiClient.get(ApiEndpoints.agentReferences);

    final rawTerminals = data['terminaux'] ?? data['terminals'] ?? const [];
    if (rawTerminals is List) {
      _terminals = rawTerminals
          .whereType<Map>()
          .map((e) => TerminalInfo.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    final rawAires = data['aires'] ??
        data['airesStockage'] ??
        data['zonesStockage'] ??
        data['zones'] ??
        const [];
    if (rawAires is List) {
      _goodsZones = rawAires
          .whereType<Map>()
          .map((e) => GoodsZone.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
  }

  /// Recherche / liste les marchandises depuis `GET /v1/agents/goods?q=...`.
  Future<List<GoodsModel>> searchGoods(String query) async {
    final trimmed = query.trim();
    final raw = await apiClient.getRaw(
      ApiEndpoints.agentGoods,
      queryParameters: trimmed.isNotEmpty ? {'q': trimmed} : {'q': ''},
    );

    List<dynamic> rawList = const [];
    if (raw is List) {
      rawList = raw;
    } else if (raw is Map) {
      final candidate = raw['marchandises'] ??
          raw['items'] ??
          raw['data'] ??
          raw['resultats'] ??
          const [];
      if (candidate is List) rawList = candidate;
    }

    _items = rawList
        .whereType<Map>()
        .map((e) => GoodsModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    return List.unmodifiable(_items);
  }

  List<GoodsModel> getAll() => List.unmodifiable(_items);

  GoodsModel? getById(String? id) {
    if (id == null) return null;
    for (final g in _items) {
      if (g.id == id) return g;
    }
    return null;
  }

  TerminalInfo terminalById(String id, {String fallbackName = ''}) {
    for (final t in _terminals) {
      if (t.id == id) return t;
    }
    return TerminalInfo(
      id: id,
      name: fallbackName.isNotEmpty ? fallbackName : id,
      operatorName: '',
      defaultPosMode: 'zone',
    );
  }

  List<GoodsZone> zonesForTerminal(String terminalId) {
    final matching = _goodsZones
        .where((z) => z.terminalId.isEmpty || z.terminalId == terminalId)
        .toList();
    return matching.isNotEmpty ? matching : _goodsZones;
  }

  String describePlace(GoodsModel? g) {
    if (g == null) return 'Position non renseignée';
    if (g.zoneName != null && g.zoneName!.isNotEmpty) {
      return '${g.zoneName}${g.gps != null ? ' (point GPS)' : ''}';
    }
    if (g.zoneId != null) {
      final zn = _goodsZones.firstWhere(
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

  /// Met à jour l'aire/zone de la marchandise via `PATCH /v1/agents/goods/{id}`.
  Future<List<GoodsModel>> updateZone(String goodsId, String zoneId) async {
    await apiClient.patch(
      ApiEndpoints.agentGoodsById(goodsId),
      data: {'aireId': zoneId, 'zoneId': zoneId},
    );
    final zone = _goodsZones.where((z) => z.id == zoneId).firstOrNull;
    _replaceLocal(
      goodsId,
      (g) => g.copyWith(zoneId: zoneId, zoneName: zone?.name),
    );
    return getAll();
  }

  /// Enregistre le point GPS exact via `PATCH /v1/agents/goods/{id}`.
  Future<List<GoodsModel>> recordGps(
    String goodsId, {
    required GpsPoint point,
  }) async {
    await apiClient.patch(
      ApiEndpoints.agentGoodsById(goodsId),
      data: {
        'latitude': double.tryParse(point.lat),
        'longitude': double.tryParse(point.lon),
        'precision': point.accuracyMeters,
      },
    );
    _replaceLocal(goodsId, (g) => g.copyWith(gps: point));
    return getAll();
  }

  /// Met à jour le statut (`en_attente` / `prete`) via `PATCH /v1/agents/goods/{id}`.
  Future<List<GoodsModel>> updateStatus(
    String goodsId,
    GoodsStatus status,
  ) async {
    await apiClient.patch(
      ApiEndpoints.agentGoodsById(goodsId),
      data: {'statut': status.apiValue},
    );
    _replaceLocal(goodsId, (g) => g.copyWith(status: status));
    return getAll();
  }

  /// Téléverse la vraie photo prise via `POST /v1/agents/photos` (`multipart/form-data`).
  Future<List<GoodsModel>> uploadPhoto({
    required String goodsId,
    required String photoPath,
    String? rendezVous,
    String motif = 'litige',
    int? nowMinutes,
  }) async {
    final idempotencyKey = _generateIdempotencyKey();
    final formData = FormData.fromMap({
      'fichier': await MultipartFile.fromFile(photoPath),
      'marchandiseId': goodsId,
      if (rendezVous != null && rendezVous.isNotEmpty) 'rendezVous': rendezVous,
      'motif': motif,
    });

    await apiClient.postMultipart(
      ApiEndpoints.agentPhotos,
      formData: formData,
      headers: {
        'Idempotency-Key': idempotencyKey,
        'idempotency-key': idempotencyKey,
      },
    );

    final now = DateTime.now();
    final mins = nowMinutes ?? (now.hour * 60 + now.minute);
    _replaceLocal(
      goodsId,
      (g) => g.copyWith(photoAtMinutes: mins, photoPath: photoPath),
    );
    return getAll();
  }

  void clear() {
    _items = const [];
    _goodsZones = const [];
    _terminals = const [];
  }

  void _replaceLocal(String goodsId, GoodsModel Function(GoodsModel) updater) {
    final idx = _items.indexWhere((g) => g.id == goodsId);
    if (idx < 0) return;
    final copy = List<GoodsModel>.of(_items);
    copy[idx] = updater(copy[idx]);
    _items = copy;
  }
}
