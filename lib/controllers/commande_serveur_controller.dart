import 'package:pili_pili/services/database_manager.dart';
import 'package:pili_pili/services/session_manager.dart';

class CommandeServeurController {
  Future<List<Map<String, dynamic>>> chargerTables() async {
    final id = await SessionManager.getUserId();
    if (id == null) return [];
    return DatabaseManager.getTablesDuServeur(id);
  }

  Future<List<Map<String, dynamic>>> chargerCommandes() async {
    final id = await SessionManager.getUserId();
    if (id == null) return [];
    return DatabaseManager.getCommandesEnCoursServeur(id);
  }

  Future<List<Map<String, dynamic>>> chargerLignes(List<int> commandeIds) {
    return DatabaseManager.getLignesCommandes(commandeIds);
  }

  Future<bool> terminerPreparation(int commandeId) {
    return DatabaseManager.terminerPreparation(commandeId);
  }

  Future<bool> marquerServie(int commandeId) async {
    final id = await SessionManager.getUserId();
    if (id == null) return false;
    return DatabaseManager.marquerCommandeServie(commandeId, id);
  }
}