import 'package:flutter/material.dart';
import 'package:pili_pili/pages/page_commande_a_livrer.dart';
import 'package:pili_pili/providers/panier_provider.dart';
import 'package:provider/provider.dart';
import 'package:pili_pili/pages/admin/gestion_utilisateurs.dart';
import 'package:pili_pili/pages/auth/login_register.dart';
import 'package:pili_pili/services/database_manager.dart';
import 'package:pili_pili/pages/admin/page_admin.dart';
import 'package:pili_pili/providers/categorie_provider.dart';
import 'package:pili_pili/providers/produit_provider.dart';
import 'package:pili_pili/providers/commande_provider.dart';
import 'package:pili_pili/providers/commande_cuisine_provider.dart';
import 'package:pili_pili/providers/notification_provider.dart';
import 'package:pili_pili/pages/page_commande_a_livrer.dart';
import 'package:pili_pili/providers/commande_livreur_provider.dart';
import 'package:pili_pili/pages/page_historique_livraisons.dart';
import 'package:pili_pili/pages/page_commandes_terminees.dart';
import 'package:pili_pili/pages/page_mes_tables.dart';
import 'package:pili_pili/pages/page_commandes_serveur.dart';
import 'package:pili_pili/providers/commande_serveur_provider.dart';
import 'package:pili_pili/pages/admin/page_gestion_produits.dart';
import 'package:pili_pili/providers/produit_admin_provider.dart';
import 'package:pili_pili/pages/page_cuisine.dart';
import './widgets/widgets_page_accueil.dart';
import 'pages/ma_page_accueil.dart';
import './pages/page_favoris.dart';
import './pages/page_commandes.dart';
import './pages/page_profil.dart';
import './routes/app_routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await DatabaseManager.initDb();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CategorieProvider()..chargerCategories()),
        ChangeNotifierProvider(create: (_) => ProduitProvider()..chargerProduits()),
        ChangeNotifierProvider(create: (_) => CommandeProvider()..chargerCommandes()),
        ChangeNotifierProvider(create: (_) => PanierProvider()),
        ChangeNotifierProvider(create: (_) => CommandeCuisineProvider()..chargerCommandes()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()..chargerNotifications()),
        ChangeNotifierProvider(create: (_) => CommandeLivreurProvider()..chargerCommandes()),
        ChangeNotifierProvider(create: (_) => CommandeServeurProvider()..chargerTout()),
        ChangeNotifierProvider(create: (_) => ProduitAdminProvider()),
      ],
      child: const MonAppli(),
    ),
  );
}

class MonAppli extends StatelessWidget {
  const MonAppli({super.key});

  @override
  Widget build(BuildContext context) {

    //a enlever apres qaund onva integrer supabase 
    context.read<CommandeCuisineProvider>().lierCommandeProviderClient(context.read<CommandeProvider>());

    context.read<CommandeProvider>().lierNotificationProvider(context.read<NotificationProvider>());

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'pili-pili',
      initialRoute: AppRoutes.accueil,
      routes: {
        AppRoutes.accueil: (context) => const MainPage(),
        AppRoutes.favoris: (context) => const PageFavoris(),
        AppRoutes.commandes: (context) => const PageCommandes(),
        AppRoutes.profil: (context) => const PageProfil(),
        AppRoutes.loginRegister: (context) => const LoginRegisterPage(),
        AppRoutes.admin: (context) => const DashboardAdmin(),
        AppRoutes.utilisateur: (context) => const ListeUtilisateurs(),
        AppRoutes.cuisine: (context) => const PageCuisine(),
        AppRoutes.commandeAlivrer: (context) => const PageCommandesALivrer(),
        AppRoutes.historiqueLivraisons: (context) => const PageHistoriqueLivraisons(),
        AppRoutes.commandesTerminees: (context) => const PageCommandesTerminees(),
        AppRoutes.mesTables: (context) => const PageMesTables(),
        AppRoutes.commandesServeur: (context) => const PageCommandesServeur(),
        AppRoutes.gestionProduits: (context) => const PageGestionProduits(),
      },
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    PageAccueil(),
    PageFavoris(),
    PageCommandes(),
    PageProfil(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}