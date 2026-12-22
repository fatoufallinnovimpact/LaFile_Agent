import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lafile_agent/core/di/app_providers.dart';
import 'package:lafile_agent/core/utils/app_constants.dart';
import 'package:lafile_agent/main.dart';

void main() {
  testWidgets('Parcours Splash -> Onboarding -> Connexion -> Accueil Agent',
      (tester) async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: AppConstants.supportedLocales,
        path: AppConstants.translationsPath,
        fallbackLocale: AppConstants.fallbackLocale,
        startLocale: AppConstants.fallbackLocale,
        saveLocale: false,
        child: const AppProviders(child: LaFileAgentApp()),
      ),
    );
    await tester.pump();

    // Splash affiché
    expect(find.text('Application agent'), findsOneWidget);

    // Fin du timer du Splash -> transition vers Onboarding
    await tester.pump(AppConstants.splashHoldDuration);
    await tester.pumpAndSettle();
    expect(find.text('Passer'), findsOneWidget);
    expect(find.text('Scannez en un geste'), findsOneWidget);

    // Clic sur Passer -> page de connexion
    await tester.tap(find.text('Passer'));
    await tester.pumpAndSettle();
    expect(find.text('Continuer'), findsOneWidget);

    // Saisie du matricule puis clic manuel sur Continuer
    await tester.enterText(find.byType(TextField), 'PAD-2231');
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    expect(find.text('Bonjour Rokhaya'), findsOneWidget);

    // Saisie du code PIN 246810 -> connexion réussie
    for (final digit in ['2', '4', '6', '8', '1', '0']) {
      await tester.tap(find.text(digit));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('Bonjour Rokhaya'), findsNothing);
    expect(find.text('Marchandises'), findsWidgets);

    // Changement de langue en direct depuis les initiales -> anglais instantané
    await tester.tap(find.text('RM'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Langue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    // La modale compte ET la page d'accueil derrière sont immédiatement en anglais
    expect(find.text('End of shift'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Cargo'), findsWidgets);
  });
}
