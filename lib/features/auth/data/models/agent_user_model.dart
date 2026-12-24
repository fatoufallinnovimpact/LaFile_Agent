import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';

enum AgentMode {
  goods,
  zone,
  pickup,
  balise,
}

extension AgentModeExt on AgentMode {
  String get label {
    switch (this) {
      case AgentMode.goods:
        return 'nav.goods'.tr();
      case AgentMode.zone:
        return 'nav.zone'.tr();
      case AgentMode.pickup:
        return 'nav.pickup'.tr();
      case AgentMode.balise:
        return 'nav.balise'.tr();
    }
  }

  String get pageTitle {
    switch (this) {
      case AgentMode.goods:
        return 'nav.goods'.tr();
      case AgentMode.zone:
        return 'nav.zone_title'.tr();
      case AgentMode.pickup:
        return 'nav.pickup'.tr();
      case AgentMode.balise:
        return 'nav.balise'.tr();
    }
  }

  /// Convertit un poste renvoyé par l'API (`"postes": ["zone", ...]`) en [AgentMode].
  static AgentMode? fromApiValue(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'marchandises':
      case 'marchandise':
      case 'goods':
      case 'terrain':
        return AgentMode.goods;
      case 'zone':
      case 'zone_approche':
      case 'approche':
        return AgentMode.zone;
      case 'enlevement':
      case 'enlèvement':
      case 'pickup':
      case 'chargement':
        return AgentMode.pickup;
      case 'balise':
      case 'balises':
        return AgentMode.balise;
      default:
        return null;
    }
  }
}

enum AccessState { actif, provisoire, bloque }

class AgentUserModel extends Equatable {
  final String id;
  final String name;
  final String role;
  final String site;
  final String matricule;
  final String? langue;
  final List<AgentMode> allowedModes;
  final String? pin;
  final String? tempCode;
  final AccessState accessState;
  final int failedTries;
  final String lastLogin;

  const AgentUserModel({
    required this.id,
    required this.name,
    required this.role,
    required this.site,
    required this.matricule,
    this.langue,
    required this.allowedModes,
    this.pin,
    this.tempCode,
    this.accessState = AccessState.actif,
    this.failedTries = 0,
    this.lastLogin = 'Jamais',
  });

  /// Construit un [AgentUserModel] depuis l'objet `profil` renvoyé par `/v1/auth/agents/login`.
  factory AgentUserModel.fromProfilJson(Map<String, dynamic> json) {
    final rawPostes = json['postes'];
    final modes = <AgentMode>[];
    if (rawPostes is List) {
      for (final item in rawPostes) {
        final mapped = AgentModeExt.fromApiValue(item.toString());
        if (mapped != null && !modes.contains(mapped)) {
          modes.add(mapped);
        }
      }
    }

    final libelleRole = (json['libelleRole'] ?? '').toString().trim();
    final rawRole = (json['role'] ?? '').toString().trim();

    return AgentUserModel(
      id: (json['id'] ?? '').toString(),
      name: (json['nom'] ?? '').toString().trim(),
      role: libelleRole.isNotEmpty ? libelleRole : rawRole,
      site: (json['site'] ?? '').toString().trim(),
      matricule: (json['matricule'] ?? '').toString().trim(),
      langue: json['langue']?.toString().trim(),
      allowedModes: modes,
    );
  }

  String get firstName {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts
        .take(2)
        .map((p) => p.isNotEmpty ? p[0].toUpperCase() : '')
        .join();
  }

  AgentUserModel copyWith({
    String? langue,
    String? pin,
    bool clearTempCode = false,
    String? tempCode,
    AccessState? accessState,
    int? failedTries,
    String? lastLogin,
  }) {
    return AgentUserModel(
      id: id,
      name: name,
      role: role,
      site: site,
      matricule: matricule,
      langue: langue ?? this.langue,
      allowedModes: allowedModes,
      pin: pin ?? this.pin,
      tempCode: clearTempCode ? null : (tempCode ?? this.tempCode),
      accessState: accessState ?? this.accessState,
      failedTries: failedTries ?? this.failedTries,
      lastLogin: lastLogin ?? this.lastLogin,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        role,
        site,
        matricule,
        langue,
        allowedModes,
        pin,
        tempCode,
        accessState,
        failedTries,
        lastLogin,
      ];
}
