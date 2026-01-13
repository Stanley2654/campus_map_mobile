// test/widget_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mapdang_mobile/main.dart';

void main() {
  testWidgets('Application démarre correctement - Test de smoke', (WidgetTester tester) async {
    // Build notre app et déclenche un frame
    await tester.pumpWidget(const MapDangApp());

    // Vérifie que l'onboarding apparaît (le premier slide avec "MapDang")
    expect(find.text('MapDang'), findsOneWidget);
    expect(find.text('Université de Ngaoundéré'), findsOneWidget);

    // Vérifie qu'il y a un bouton "Suivant" sur la première slide
    expect(find.text('Suivant'), findsOneWidget);

    // Vérifie le bouton "Passer" pour sauter l'onboarding
    expect(find.text('Passer'), findsOneWidget);

    // Vérifie que l'icône de carte est présente
    expect(find.byIcon(Icons.map), findsAtLeast(1));
  });

  testWidgets('Navigation à travers les slides d\'onboarding', (WidgetTester tester) async {
    await tester.pumpWidget(const MapDangApp());

    // Slide 1: MapDang
    expect(find.text('MapDang'), findsOneWidget);
    expect(find.text('Suivant'), findsOneWidget);

    // Clique sur "Suivant"
    await tester.tap(find.text('Suivant'));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));

    // Slide 2: Étudiant / Visiteur
    expect(find.text('Étudiant / Visiteur'), findsOneWidget);
    expect(find.text('Accès consultation carte'), findsOneWidget);

    // Clique sur "Suivant"
    await tester.tap(find.text('Suivant'));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));

    // Slide 3: Carte Interactive
    expect(find.text('Carte Interactive'), findsOneWidget);
    expect(find.text('Trouvez votre chemin sur le campus'), findsOneWidget);

    // Clique sur "Suivant"
    await tester.tap(find.text('Suivant'));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));

    // Slide 4: Emploi du temps (dernier slide)
    expect(find.text('Emploi du temps'), findsOneWidget);
    expect(find.text('Visualisez vos cours sur la carte'), findsOneWidget);
    expect(find.text('Commencer'), findsOneWidget); // Bouton "Commencer" sur le dernier slide
  });

  testWidgets('Sauter l\'onboarding et aller à l\'écran d\'authentification', (WidgetTester tester) async {
    await tester.pumpWidget(const MapDangApp());

    // Clique sur "Passer"
    await tester.tap(find.text('Passer'));
    await tester.pumpAndSettle();

    // Vérifie qu'on arrive sur l'écran d'authentification
    expect(find.text('MapDang'), findsOneWidget);
    expect(find.text('Étudiant / Visiteur'), findsOneWidget);
    expect(find.text('ZONE ADMIN'), findsOneWidget);
    expect(find.text('OK'), findsOneWidget); // Bouton d'accès admin
  });

  testWidgets('Accès à l\'écran principal utilisateur', (WidgetTester tester) async {
    await tester.pumpWidget(const MapDangApp());

    // Passe directement à l'écran d'authentification
    await tester.tap(find.text('Passer'));
    await tester.pumpAndSettle();

    // Clique sur "Étudiant / Visiteur"
    await tester.tap(find.text('Étudiant / Visiteur'));
    await tester.pumpAndSettle();

    // Vérifie qu'on arrive sur l'écran principal
    expect(find.text('MapDang'), findsOneWidget); // Dans l'AppBar
    expect(find.byType(GoogleMap), findsOneWidget); // La carte Google Maps
    expect(find.text('Rechercher (ex: Amphi 500)...'), findsOneWidget); // Barre de recherche
  });

  testWidgets('Accès à l\'écran de connexion admin', (WidgetTester tester) async {
    await tester.pumpWidget(const MapDangApp());

    // Passe directement à l'écran d'authentification
    await tester.tap(find.text('Passer'));
    await tester.pumpAndSettle();

    // Clique sur "OK" dans la zone admin
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    // Vérifie qu'on arrive sur l'écran de connexion admin
    expect(find.text('Administration'), findsOneWidget);
    expect(find.text('Connexion sécurisée'), findsOneWidget);
    expect(find.text('Mot de passe admin'), findsOneWidget);
    expect(find.text('Se Connecter'), findsOneWidget);
  });

  testWidgets('Connexion admin avec mot de passe correct', (WidgetTester tester) async {
    await tester.pumpWidget(const MapDangApp());

    // Navigation jusqu'à l'écran de connexion admin
    await tester.tap(find.text('Passer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    // Entre le mot de passe
    await tester.enterText(find.byType(TextFormField), 'admin');
    await tester.pump();

    // Clique sur "Se Connecter"
    await tester.tap(find.text('Se Connecter'));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    // Vérifie qu'on arrive sur l'écran admin
    expect(find.text('Administration MapDang'), findsOneWidget);
    expect(find.byType(Switch), findsOneWidget); // Switch pour mode ajout
  });

  testWidgets('Navigation bottom bar sur l\'écran principal', (WidgetTester tester) async {
    await tester.pumpWidget(const MapDangApp());

    // Va à l'écran principal
    await tester.tap(find.text('Passer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Étudiant / Visiteur'));
    await tester.pumpAndSettle();

    // Vérifie les éléments de la bottom bar
    expect(find.text('Carte'), findsOneWidget);
    expect(find.text('EDT'), findsOneWidget);
    expect(find.text('Itinéraire'), findsOneWidget);
    expect(find.text('Plus'), findsOneWidget);

    // Vérifie les icônes
    expect(find.byIcon(Icons.map), findsAtLeast(1));
    expect(find.byIcon(Icons.schedule), findsAtLeast(1));
    expect(find.byIcon(Icons.directions), findsAtLeast(1));
    expect(find.byIcon(Icons.menu), findsAtLeast(1));
  });
}