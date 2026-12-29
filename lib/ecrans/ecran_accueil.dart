import 'dart:math';

import 'package:flutter/widgets.dart';

import 'bouton.dart';
import 'dessins.dart';

/// Le nom du jeu et un seul bouton.
class EcranAccueil extends StatelessWidget {
  const EcranAccueil({
    super.key,
    required this.surJouer,
    required this.surSources,
  });

  final VoidCallback surJouer;
  final VoidCallback surSources;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, place) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Mello',
                style: TextStyle(fontSize: 64, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: min(260, place.maxHeight * 0.3),
              child: const CustomPaint(painter: Marine()),
            ),
            const Spacer(),
            BoutonLarge(
              'Jouer',
              key: const ValueKey('jouer'),
              action: surJouer,
              hauteur: 80,
              police: 32,
            ),
            const SizedBox(height: 16),
            BoutonLarge(
              'Sources',
              key: const ValueKey('sources'),
              action: surSources,
              hauteur: 56,
              police: 22,
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
