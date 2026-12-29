import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mots_du_large/application.dart';
import 'package:mots_du_large/donnees/donnees.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'outillage.dart';

void main() {
  final donnees = vraiesDonnees();

  setUp(() => SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty());

  testWidgets('la page Sources s\'ouvre depuis l\'accueil et cite les sources',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 720);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Application(donnees: Future<Donnees>.value(donnees)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Mello'), findsOneWidget);

    final bouton = find.byKey(const ValueKey('sources'));
    expect(tester.getSize(bouton).height, greaterThanOrEqualTo(56));
    await tester.tap(bouton);
    await tester.pumpAndSettle();

    expect(find.textContaining('Lexique 4 — lexique.org'), findsOneWidget);
    expect(find.textContaining('Wiktionnaire en français'), findsOneWidget);
    expect(find.textContaining('kaikki.org'), findsWidgets);
    expect(find.textContaining('CC BY-SA 4.0'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
