import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pili_pili/providers/commande_serveur_provider.dart';
import 'package:pili_pili/style/style.dart';

class PageMesTables extends StatefulWidget {
  const PageMesTables({super.key});

  @override
  State<PageMesTables> createState() => _PageMesTablesState();
}

class _PageMesTablesState extends State<PageMesTables> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CommandeServeurProvider>().chargerTout(silencieux: true);
      }
    });
  }

  String _formatDate(String iso) {
    final d = DateTime.parse(iso).toLocal();
    final jour = d.day.toString().padLeft(2, '0');
    final mois = d.month.toString().padLeft(2, '0');
    final heure = d.hour.toString().padLeft(2, '0');
    final minute = d.minute.toString().padLeft(2, '0');
    return "$jour/$mois à $heure:$minute";
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CommandeServeurProvider>();

    return Scaffold(
      backgroundColor: StyleApplication.backgroundcolorPage,
      appBar: AppBar(
        title: const Text('Mes tables', style: StyleApplication.titre),
        backgroundColor: Colors.pink,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : RefreshIndicator(
        onRefresh: () =>
            context.read<CommandeServeurProvider>().chargerTout(silencieux: true),
        child: provider.tables.isEmpty
            ? ListView(
          children: const [
            SizedBox(height: 120),
            Icon(Icons.table_restaurant, size: 80, color: Colors.white70),
            SizedBox(height: 16),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                "Aucune table ne vous est affectée.\nL'administrateur peut vous en attribuer.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
          ],
        )
            : ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount: provider.tables.length,
          itemBuilder: (context, index) {
            final t = provider.tables[index];
            final nb = (t['commandesEnCours'] as num).toInt();

            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFFCE7EA),
                  child: Icon(Icons.table_restaurant, color: Colors.pink),
                ),
                title: Text(
                  'Table ${t['numero']}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  "${t['capacite']} places · depuis le ${_formatDate(t['affecteDepuis'])}",
                ),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: (nb > 0 ? Colors.orange : Colors.grey)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    nb > 0 ? '$nb en cours' : 'Aucune commande',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: nb > 0 ? Colors.orange : Colors.grey,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}