import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// 통증 정도(0~10)에 따른 색상/설명 텍스트를 계산하는 유틸리티.
/// NRS(Numeric Rating Scale) 기준: 0 없음, 1~3 약함, 4~6 보통, 7~10 심함.
class PainUtils {
  PainUtils._();

  static Color colorFor(int level) {
    if (level <= 3) return AppColors.primary;
    if (level <= 6) return AppColors.warning;
    return AppColors.danger;
  }

  static String labelFor(int level) {
    if (level == 0) return '통증 없음';
    if (level <= 3) return '약한 통증';
    if (level <= 6) return '보통 통증';
    return '심한 통증';
  }
}
