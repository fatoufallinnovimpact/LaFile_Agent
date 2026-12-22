import '../models/agent_user_model.dart';

/// Repository d'authentification des agents (données locales prêtes à être branchées à une API).
class AuthRepository {
  AuthRepository() : _users = List<AgentUserModel>.of(_seedUsers());

  final List<AgentUserModel> _users;

  static List<AgentUserModel> _seedUsers() => const [
        AgentUserModel(
          id: 'U3',
          name: 'Rokhaya Mbaye',
          role: 'Agent de terrain',
          site: 'Terminal à conteneurs',
          matricule: 'PAD-2231',
          allowedModes: [AgentMode.goods, AgentMode.pickup],
          pin: '246810',
          lastLogin: '07:39',
        ),
        AgentUserModel(
          id: 'U4',
          name: 'Awa Diallo',
          role: 'Agent de zone',
          site: 'Parking GFC',
          matricule: 'PAD-2318',
          allowedModes: [AgentMode.zone],
          pin: '135790',
          lastLogin: '07:40',
        ),
        AgentUserModel(
          id: 'U5',
          name: 'Babacar Faye',
          role: 'Agent du poste des balises',
          site: 'Poste des balises, Sortie Nord',
          matricule: 'PAD-2405',
          allowedModes: [AgentMode.balise],
          pin: '112358',
          lastLogin: '07:22',
        ),
        AgentUserModel(
          id: 'U6',
          name: 'Souleymane Diouf',
          role: 'Agent de terrain',
          site: 'Terminal roulier',
          matricule: 'PAD-2260',
          allowedModes: [AgentMode.goods, AgentMode.pickup],
          tempCode: '731904',
          accessState: AccessState.provisoire,
          lastLogin: 'Jamais',
        ),
        AgentUserModel(
          id: 'U7',
          name: 'Ibrahima Sarr',
          role: "Chef d'équipe",
          site: 'Terminal à conteneurs et Parking GFC',
          matricule: 'PAD-2102',
          allowedModes: [
            AgentMode.goods,
            AgentMode.zone,
            AgentMode.pickup,
            AgentMode.balise,
          ],
          pin: '908070',
          lastLogin: '06:45',
        ),
      ];

  AgentUserModel? findByMatricule(String raw) {
    final normalized = raw.trim().toUpperCase();
    for (final user in _users) {
      if (user.matricule.toUpperCase() == normalized) {
        return user;
      }
    }
    return null;
  }

  AgentUserModel updateUser(AgentUserModel updated) {
    final index = _users.indexWhere((u) => u.id == updated.id);
    if (index >= 0) {
      _users[index] = updated;
    }
    return updated;
  }
}
