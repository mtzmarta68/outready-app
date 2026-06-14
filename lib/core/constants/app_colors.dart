import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // --- Brand ---
  static const primary       = Color(0xFF2D6A4F);
  static const primaryLight  = Color(0xFF52B788);
  static const primaryDark   = Color(0xFF1B4332);

  // --- Background ---
  static const background     = Color(0xFF0F1117);
  static const backgroundCard = Color(0xFF1A1D27);
  static const backgroundInput = Color(0xFF232635);

  // --- Text ---
  static const textPrimary   = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFFB0B3C1);
  static const textHint      = Color(0xFF6B6F80);

  // --- Air Quality ---
  static const aqGood        = Color(0xFF52B788); // PM2.5 <= 12
  static const aqModerate    = Color(0xFFFFD166); // PM2.5 <= 35
  static const aqSensitive   = Color(0xFFEF9F27); // PM2.5 <= 55
  static const aqUnhealthy   = Color(0xFFE63946); // PM2.5 <= 150
  static const aqHazardous   = Color(0xFF9B2226); // PM2.5 > 150

  // --- Activity Score ---
  static const scoreExcellent = Color(0xFF52B788); // 80-100
  static const scoreGood      = Color(0xFFFFD166); // 60-79
  static const scoreFair      = Color(0xFFEF9F27); // 40-59
  static const scorePoor      = Color(0xFFE63946); // 0-39

  // --- UI Accents ---
  static const accent        = Color(0xFF74C69D);
  static const border        = Color(0xFF2A2D3E);
  static const shadow        = Color(0x33000000);

  // Returneaza culoarea corecta pentru un scor dat
  static Color forScore(int score) {
    if (score >= 80) return scoreExcellent;
    if (score >= 60) return scoreGood;
    if (score >= 40) return scoreFair;
    return scorePoor;
  }

  // Returneaza culoarea corecta pentru PM2.5
  static Color forPm25(double pm25) {
    if (pm25 <= 12)  return aqGood;
    if (pm25 <= 35)  return aqModerate;
    if (pm25 <= 55)  return aqSensitive;
    if (pm25 <= 150) return aqUnhealthy;
    return aqHazardous;
  }
}