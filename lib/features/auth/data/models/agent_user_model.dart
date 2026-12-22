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
}

enum AccessState { actif, provisoire, bloque }

class AgentUserModel extends Equatable {
  final String id;
  final String name;
  final String role;
  final String site;
  final String matricule;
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
    required this.allowedModes,
    this.pin,
    this.tempCode,
    this.accessState = AccessState.actif,
    this.failedTries = 0,
    this.lastLogin = 'Jamais',
  });

  String get firstName => name.split(' ').first;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts
        .take(2)
        .map((p) => p.isNotEmpty ? p[0].toUpperCase() : '')
        .join();
  }

  AgentUserModel copyWith({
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
        allowedModes,
        pin,
        tempCode,
        accessState,
        failedTries,
        lastLogin,
      ];
}
