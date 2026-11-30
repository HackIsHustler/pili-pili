import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pili_pili/models/commande.dart';
import 'package:pili_pili/providers/commande_serveur_provider.dart';
import 'package:pili_pili/widgets/widget_details_commande_cuisine.dart';
import 'package:pili_pili/widgets/zone_de_message.dart';
import 'package:pili_pili/style/style.dart';

class PageCommandesServeur extends StatefulWidget {
  const PageCommandesServeur({super.key});

  @override
  State<PageCommandesServeur> createState() => _PageCommandesServeurState();
}

class _PageCommandesServeurState extends State<PageCommandesServeur> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CommandeServeurProvider>().chargerTout(silencieux: true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CommandeServeurProvider>();

    final erreur = provider.erreur;
    if (erreur != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        SnackBarHelper.error(context, erreur);
        context.read<CommandeServeurProvider>().effacerErreur();
      });
    }

    return Scaffold(
      backgroundColor: StyleApplication.backgroundcolorPage,
      appBar: AppBar(
        title: const Text('Commandes en cours', style: StyleApplication.titre),
        backgroundColor: Colors.pink,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : RefreshIndicator(
        onRefresh: () =>
            context.read<CommandeServeurProvider>().chargerTout(silencieux: true),
        child: provider.commandes.isEmpty
            ? ListView(
          children: const [
            SizedBox(height: 120),
            Icon(Icons.room_service, size: 80, color: Colors.white70),
            SizedBox(height: 16),
            Center(
              child: Text(
                'Aucune commande en cours',
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
            ),
          ],
        )
            : ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount: provider.commandes.length,
          itemBuilder: (context, index) {
            return _CarteCommandeServeur(
              map: provider.commandes[index],
              lignes: provider.lignesPour(provider.commandes[index]['id'] as int),
            );
          },
        ),
      ),
    );
  }
}

class _CarteCommandeServeur extends StatelessWidget {
  final Map<String, dynamic> map;
  final List<Map<String, dynamic>> lignes;

  const _CarteCommandeServeur({required this.map, required this.lignes});

  String _format(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return "$m:$s";
  }

  Widget _bandeau(IconData icone, String texte, Color couleur) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: couleur.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icone, size: 18, color: couleur),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              texte,
              style: TextStyle(color: couleur, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _servir(BuildContext context, int id) async {
    final ok = await context.read<CommandeServeurProvider>().marquerServie(id);
    if (!context.mounted) return;
    if (ok) {
      SnackBarHelper.success(context, "Commande servie");
    } else {
      SnackBarHelper.warning(context, "Cette commande n'est plus à servir");
    }
  }

  Widget _avancement(BuildContext context, Commande c) {
    switch (c.statut) {
      case 'en_attente':
        return _bandeau(Icons.hourglass_top, "En attente de la cuisine", Colors.grey);

      case 'en_preparation':
        final restant = c.tempsRestant ?? Duration.zero;
        return _bandeau(
          Icons.local_fire_department,
          "En préparation · prête dans ${_format(restant)}",
          Colors.orange,
        );

      default: // termine
        return Column(
          children: [
            _bandeau(Icons.check_circle, "Prête à servir", Colors.green),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _servir(context, c.id!),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                icon: const Icon(Icons.room_service, size: 20),
                label: const Text(
                  "Marquer comme servie",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Commande.fromMap(map);
    final pretes = c.statut == 'termine';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: pretes ? Colors.green : Colors.transparent,
          width: 2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Commande #${c.numeroCommande}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            DetailsCommandeCuisine(
              type: c.type,
              numeroTable: map['tableNumero'] as int?,
              lignes: lignes,
            ),
            const SizedBox(height: 12),
            _avancement(context, c),
          ],
        ),
      ),
    );
  }
}