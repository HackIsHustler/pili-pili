import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:pili_pili/models/produit.dart';
import 'package:pili_pili/pages/admin/ajout_produit.dart';
import 'package:pili_pili/providers/produit_admin_provider.dart';
import 'package:pili_pili/widgets/widget_confirmation_dialogue.dart';
import 'package:pili_pili/widgets/zone_de_message.dart';
import 'package:pili_pili/style/style.dart';

class PageGestionProduits extends StatefulWidget {
  const PageGestionProduits({super.key});

  @override
  State<PageGestionProduits> createState() => _PageGestionProduitsState();
}

class _PageGestionProduitsState extends State<PageGestionProduits> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ProduitAdminProvider>().chargerTout(silencieux: true);
      }
    });
  }

  Future<void> _ajouter() async {
    final ajoute = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AjoutProduitPage()),
    );
    if (ajoute == true && mounted) {
      context.read<ProduitAdminProvider>().produitAjoute();
    }
  }

  void _modifier(Produit produit) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _FormModifierProduit(produit: produit),
    );
  }

  void _supprimer(Produit produit) {
    final n = context.read<ProduitAdminProvider>().nombreCommandes(produit.id!);

    if (n > 0) {
      SnackBarHelper.warning(
        context,
        "« ${produit.nom} » figure dans $n commande(s) : suppression impossible. Rendez-le indisponible à la place.",
      );
      return;
    }

    ConfirmationDialogue.show(
      context,
      title: "Supprimer le produit",
      message: "Supprimer définitivement « ${produit.nom} » ? Cette action est irréversible.",
      confirmText: "Supprimer",
      confirmColor: Colors.red,
      onConfirm: () async {
        final ok = await context.read<ProduitAdminProvider>().supprimer(produit);
        if (!mounted) return;
        if (ok) {
          SnackBarHelper.success(context, "Produit supprimé");
        } else {
          SnackBarHelper.warning(context, "Ce produit a été commandé entre-temps : suppression annulée.");
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProduitAdminProvider>();

    final erreur = provider.erreur;
    if (erreur != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        SnackBarHelper.error(context, erreur);
        context.read<ProduitAdminProvider>().effacerErreur();
      });
    }

    return Scaffold(
      backgroundColor: StyleApplication.backgroundcolorPage,
      appBar: AppBar(
        title: const Text('Gérer les produits', style: StyleApplication.titre),
        backgroundColor: Colors.pink,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _ajouter,
        backgroundColor: Colors.white,
        foregroundColor: Colors.pink,
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : RefreshIndicator(
        onRefresh: () =>
            context.read<ProduitAdminProvider>().chargerTout(silencieux: true),
        child: provider.produits.isEmpty
            ? ListView(
          children: const [
            SizedBox(height: 120),
            Icon(Icons.restaurant_menu, size: 80, color: Colors.white70),
            SizedBox(height: 16),
            Center(
              child: Text(
                'Aucun produit',
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
            ),
          ],
        )
            : ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
          itemCount: provider.produits.length,
          itemBuilder: (context, index) {
            final p = provider.produits[index];
            return _CarteProduit(
              produit: p,
              categorie: provider.nomCategorie(p.id!),
              nombreCommandes: provider.nombreCommandes(p.id!),
              onToggle: () =>
                  context.read<ProduitAdminProvider>().basculerDisponibilite(p),
              onEdit: () => _modifier(p),
              onDelete: () => _supprimer(p),
            );
          },
        ),
      ),
    );
  }
}

class _CarteProduit extends StatelessWidget {
  final Produit produit;
  final String categorie;
  final int nombreCommandes;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CarteProduit({
    required this.produit,
    required this.categorie,
    required this.nombreCommandes,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  Widget _image() {
    final fichier = File(produit.imageUrl);
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: fichier.existsSync()
          ? Image.file(fichier, width: 64, height: 64, fit: BoxFit.cover)
          : Container(
        width: 64,
        height: 64,
        color: Colors.grey[200],
        child: const Icon(Icons.image_not_supported, color: Colors.grey),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dispo = produit.disponible;

    return Opacity(
      opacity: dispo ? 1 : 0.6,
      child: Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  _image(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          produit.nom,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "$categorie · ${produit.prix.toInt()} fcfa · ${produit.dureePreparation} min",
                          style: const TextStyle(color: Colors.grey, fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Switch(
                    value: dispo,
                    activeThumbColor: Colors.pink,
                    onChanged: (_) => onToggle(),
                  ),
                  Text(
                    dispo ? 'Disponible' : 'Indisponible',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: dispo ? Colors.green : Colors.red,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Modifier',
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: onEdit,
                  ),
                  IconButton(
                    tooltip: nombreCommandes > 0
                        ? 'Déjà commandé : suppression impossible'
                        : 'Supprimer',
                    icon: Icon(
                      Icons.delete,
                      color: nombreCommandes > 0 ? Colors.grey : Colors.red,
                    ),
                    onPressed: onDelete,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- Formulaire de modification ----------

class _FormModifierProduit extends StatefulWidget {
  final Produit produit;
  const _FormModifierProduit({required this.produit});

  @override
  State<_FormModifierProduit> createState() => _FormModifierProduitState();
}

class _FormModifierProduitState extends State<_FormModifierProduit> {
  late final TextEditingController _nom;
  late final TextEditingController _description;
  late final TextEditingController _prix;
  late final TextEditingController _duree;
  int? _categorieId;
  late bool _disponible;
  File? _nouvelleImage;
  bool _isSaving = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final p = widget.produit;
    _nom = TextEditingController(text: p.nom);
    _description = TextEditingController(text: p.description ?? '');
    _prix = TextEditingController(
      text: p.prix == p.prix.roundToDouble() ? p.prix.toInt().toString() : p.prix.toString(),
    );
    _duree = TextEditingController(text: p.dureePreparation.toString());
    _disponible = p.disponible;

    // Si la catégorie du produit n'existe plus, on laisse le champ vide
    // (une valeur absente de la liste ferait planter le menu déroulant)
    final categories = context.read<ProduitAdminProvider>().categories;
    _categorieId = categories.any((c) => c.id == p.categorieId) ? p.categorieId : null;
  }

  @override
  void dispose() {
    _nom.dispose();
    _description.dispose();
    _prix.dispose();
    _duree.dispose();
    super.dispose();
  }

  Future<void> _choisirImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.pink),
              title: const Text("Prendre une photo"),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.pink),
              title: const Text("Choisir dans la galerie"),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    final image = await _picker.pickImage(
      source: source,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 80,
    );
    if (image != null && mounted) {
      setState(() => _nouvelleImage = File(image.path));
    }
  }

  Future<void> _enregistrer() async {
    setState(() => _isSaving = true);

    final erreur = await context.read<ProduitAdminProvider>().modifier(
      actuel: widget.produit,
      nom: _nom.text.trim(),
      description: _description.text.trim(),
      prixTexte: _prix.text.trim(),
      dureeTexte: _duree.text.trim(),
      categorieId: _categorieId,
      disponible: _disponible,
      nouvelleImage: _nouvelleImage,
    );

    if (!mounted) return;

    if (erreur != null) {
      setState(() => _isSaving = false);
      SnackBarHelper.warning(context, erreur);
      return;
    }

    SnackBarHelper.success(context, "Produit mis à jour");
    Navigator.pop(context);
  }

  Widget _apercuImage() {
    final Widget contenu;
    if (_nouvelleImage != null) {
      contenu = Image.file(_nouvelleImage!, fit: BoxFit.cover, width: double.infinity);
    } else {
      final fichier = File(widget.produit.imageUrl);
      contenu = fichier.existsSync()
          ? Image.file(fichier, fit: BoxFit.cover, width: double.infinity)
          : Container(
        color: Colors.grey[200],
        child: const Center(
          child: Icon(Icons.image_not_supported, color: Colors.grey, size: 40),
        ),
      );
    }

    return GestureDetector(
      onTap: _choisirImage,
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(height: 130, width: double.infinity, child: contenu),
          ),
          const SizedBox(height: 6),
          const Text(
            "Appuyez pour changer la photo",
            style: TextStyle(color: Colors.pink, fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<ProduitAdminProvider>().categories;

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Modifier le produit", style: StyleApplication.sousTitre),
            const SizedBox(height: 16),
            _apercuImage(),
            const SizedBox(height: 16),
            TextField(
              controller: _nom,
              decoration: const InputDecoration(labelText: "Nom", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _description,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: "Description (optionnelle)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _prix,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Prix (fcfa)",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _duree,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Préparation (min)",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _categorieId,
              hint: const Text("Choisir une catégorie"),
              decoration: const InputDecoration(
                labelText: "Catégorie",
                border: OutlineInputBorder(),
              ),
              items: categories
                  .map((c) => DropdownMenuItem<int>(value: c.id, child: Text(c.nom)))
                  .toList(),
              onChanged: (v) => setState(() => _categorieId = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text("Disponible à la commande"),
              value: _disponible,
              activeThumbColor: Colors.pink,
              onChanged: (v) => setState(() => _disponible = v),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _enregistrer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: _isSaving
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                )
                    : const Text("Enregistrer", style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}