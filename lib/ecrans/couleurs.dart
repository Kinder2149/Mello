import 'package:flutter/widgets.dart';

/// Le bord de mer : ciel, eau, sable, et l'encre des textes.
abstract final class Couleurs {
  static const fond = Color(0xFFE8F4F8);
  static const ciel = Color(0xFFC9E6F2);
  static const vague = Color(0xFFB5DDE3);
  static const sable = Color(0xFFF4E3B8);
  static const soleil = Color(0xFFF7C948);
  static const encre = Color(0xFF0B2A3C);
  static const mer = Color(0xFF0B5C7A);
  static const blanc = Color(0xFFFFFFFF);
  static const aToucher = Color(0xFFF6DFA4);

  /// Derrière la fenêtre de fin de niveau.
  static const voile = Color(0xFF7FA9B3);

  /// Posé sur la photo de famille en fond de grille.
  static const voilePhoto = Color(0x33FFFFFF);

  /// Le chemin : les étoiles, un niveau fermé et les décors.
  static const etoile = Color(0xFF854F0B);
  static const ferme = Color(0xFFD3E2E6);
  static const gris = Color(0xFF4E6773);
  static const feuille = Color(0xFF3B6D11);
  static const corail = Color(0xFFD85A30);
}
