import 'dart:math';

import 'package:flutter/widgets.dart';

import 'bouton.dart';
import 'dessins.dart';

/// Le nom du jeu et un seul bouton.
class EcranAccueil extends StatelessWidget {
  const EcranAccueil({super.key, required this.surJouer});

  final VoidCallback surJouer;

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
              height: min(260, place.maxHeight * 0.4),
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
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
