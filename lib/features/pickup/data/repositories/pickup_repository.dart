import 'dart:math';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../operations/data/models/rdv_model.dart';

/// Repository Enlèvement connecté à `POST /v1/agents/pickup` et `GET /v1/agents/appointments`.
class PickupRepository {
  PickupRepository({required this.apiClient});

  final ApiClient apiClient;
  final Random _random = Random();

  String _generateIdempotencyKey() {
    final ts = DateTime.now().microsecondsSinceEpoch;
    final rand = _random.nextInt(999999).toString().padLeft(6, '0');
    return 'pickup-$ts-$rand';
  }

  /// `GET /v1/agents/appointments` : aperçu du rendez-vous par QR ou plaque.
  Future<Map<String, dynamic>> lookupAppointment({
    String? qr,
    String? plaque,
  }) async {
    final params = <String, dynamic>{};
    if (qr != null && qr.trim().isNotEmpty) params['qr'] = qr.trim();
    if (plaque != null && plaque.trim().isNotEmpty) {
      params['plaque'] = plaque.trim().toUpperCase();
    }
    return apiClient.get(
      ApiEndpoints.agentAppointments,
      queryParameters: params,
    );
  }

  /// `POST /v1/agents/pickup` : scan au chargement (marchandise enlevée ou livrée).
  Future<ScanResultModel> submitPickup({
    String? qr,
    String? plaque,
    String? marchandise,
    required String languageCode,
  }) async {
    final idempotencyKey = _generateIdempotencyKey();
    final body = <String, dynamic>{
      'scanneLe': DateTime.now().toUtc().toIso8601String(),
    };
    if (qr != null && qr.trim().isNotEmpty) {
      body['qr'] = qr.trim();
    }
    if (plaque != null && plaque.trim().isNotEmpty) {
      body['plaque'] = plaque.trim().toUpperCase();
    }
    if (marchandise != null && marchandise.trim().isNotEmpty) {
      body['marchandise'] = marchandise.trim();
    }

    final data = await apiClient.post(
      ApiEndpoints.agentPickup,
      data: body,
      headers: {
        'accept-language': languageCode,
        'Idempotency-Key': idempotencyKey,
        'idempotency-key': idempotencyKey,
      },
    );

    final rawResultat =
        (data['resultat'] ?? data['statut'] ?? data['decision'] ?? '')
            .toString()
            .toLowerCase();
    final ok = data['ok'] == true ||
        data['enlevee'] == true ||
        data['livree'] == true ||
        rawResultat.isEmpty ||
        rawResultat.contains('accepte') ||
        rawResultat.contains('enleve') ||
        rawResultat.contains('livre') ||
        rawResultat == 'ok';

    final rawTitle = (data['titre'] ?? data['title'] ?? '').toString().trim();
    final title = rawTitle.isNotEmpty
        ? rawTitle
        : (ok
            ? 'scanner.res_goods_picked_title'.tr()
            : 'scanner.res_mismatch_title'.tr());

    final rawWhy = (data['message'] ?? data['detail'] ?? data['motif'] ?? '')
        .toString()
        .trim();
    final fallbackWhy = [
      if (marchandise != null && marchandise.isNotEmpty) marchandise,
      if (plaque != null && plaque.isNotEmpty) plaque,
    ].join(' · ');

    return ScanResultModel(
      ok: ok,
      tone: ok ? ScanResultTone.ok : ScanResultTone.ko,
      title: title,
      why: rawWhy.isNotEmpty ? rawWhy : fallbackWhy,
      kind: ScanKind.pickup,
    );
  }
}
