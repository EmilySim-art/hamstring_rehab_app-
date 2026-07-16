import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/exercise.dart';

/// 실제 GIF 애셋이 준비되기 전까지, 운동 자세를 알아볼 수 있는
/// 스틱 피겨(졸라맨) 일러스트를 그려서 보여준다.
///
/// 200x200 가상 좌표계에 자세를 그린 뒤 실제 캔버스 크기에 맞춰 확대/축소한다.
class ExercisePoseIllustration extends StatelessWidget {
  final ExercisePose pose;

  const ExercisePoseIllustration({super.key, required this.pose});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: _StickFigurePainter(pose),
    );
  }
}

class _StickFigurePainter extends CustomPainter {
  final ExercisePose pose;

  _StickFigurePainter(this.pose);

  static const double _space = 200;
  static const double _headRadius = 13;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / _space;
    canvas.save();
    canvas.translate(
      (size.width - _space * scale) / 2,
      (size.height - _space * scale) / 2,
    );
    canvas.scale(scale);

    final limbPaint = Paint()
      ..color = AppColors.primaryDark
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final headPaint = Paint()..color = AppColors.primaryDark;
    final groundPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.35)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    switch (pose) {
      case ExercisePose.standingStretch:
        _drawStandingStretch(canvas, limbPaint, headPaint, groundPaint);
        break;
      case ExercisePose.proneCurl:
        _drawProneCurl(canvas, limbPaint, headPaint, groundPaint);
        break;
      case ExercisePose.gluteBridge:
        _drawGluteBridge(canvas, limbPaint, headPaint, groundPaint);
        break;
      case ExercisePose.singleLegBalance:
        _drawSingleLegBalance(canvas, limbPaint, headPaint, groundPaint);
        break;
    }

    canvas.restore();
  }

  void _line(Canvas canvas, Paint paint, Offset a, Offset b) {
    canvas.drawLine(a, b, paint);
  }

  /// 서서 상체를 숙여 앞으로 뻗은 다리를 향해 스트레칭하는 자세
  void _drawStandingStretch(
      Canvas canvas, Paint limb, Paint head, Paint ground) {
    canvas.drawLine(const Offset(20, 182), const Offset(185, 182), ground);

    const hip = Offset(88, 118);
    const backFoot = Offset(78, 182);
    const frontKnee = Offset(138, 150);
    const frontFoot = Offset(168, 180);
    const shoulder = Offset(128, 84);
    const hand = Offset(162, 138);

    _line(canvas, limb, hip, backFoot); // 뒷다리(지지 다리)
    _line(canvas, limb, hip, frontKnee); // 앞다리 허벅지
    _line(canvas, limb, frontKnee, frontFoot); // 앞다리 종아리
    _line(canvas, limb, hip, shoulder); // 숙인 상체
    _line(canvas, limb, shoulder, hand); // 뻗은 팔

    canvas.drawCircle(const Offset(133, 72), _headRadius, head);
  }

  /// 엎드려서 한쪽 무릎을 굽혀 발뒤꿈치를 엉덩이 쪽으로 당기는 자세
  void _drawProneCurl(Canvas canvas, Paint limb, Paint head, Paint ground) {
    canvas.drawLine(const Offset(15, 150), const Offset(185, 150), ground);

    const shoulder = Offset(50, 138);
    const hip = Offset(108, 140);
    const straightFoot = Offset(172, 146);
    const knee = Offset(150, 138);
    const heel = Offset(138, 92);
    const hand = Offset(24, 118);

    _line(canvas, limb, shoulder, hip); // 엎드린 상체
    _line(canvas, limb, shoulder, hand); // 팔
    _line(canvas, limb, hip, straightFoot); // 펴고 있는 다리
    _line(canvas, limb, hip, knee); // 구부리는 다리 허벅지
    _line(canvas, limb, knee, heel); // 위로 들어올린 종아리

    canvas.drawCircle(const Offset(37, 135), _headRadius, head);
  }

  /// 누운 자세에서 엉덩이를 들어올려 브릿지 모양을 유지하는 자세
  void _drawGluteBridge(Canvas canvas, Paint limb, Paint head, Paint ground) {
    canvas.drawLine(const Offset(15, 182), const Offset(185, 182), ground);

    const shoulder = Offset(46, 152);
    const hip = Offset(102, 108);
    const knee = Offset(142, 150);
    const foot = Offset(150, 182);
    const hand = Offset(20, 172);

    _line(canvas, limb, shoulder, hip); // 들어올린 몸통
    _line(canvas, limb, hip, knee); // 허벅지
    _line(canvas, limb, knee, foot); // 종아리
    _line(canvas, limb, shoulder, hand); // 바닥을 짚은 팔

    canvas.drawCircle(const Offset(32, 150), _headRadius, head);
  }

  /// 한 다리로 서서 양팔을 벌려 균형을 잡는 자세
  void _drawSingleLegBalance(
      Canvas canvas, Paint limb, Paint head, Paint ground) {
    canvas.drawLine(const Offset(20, 182), const Offset(185, 182), ground);

    const shoulder = Offset(100, 58);
    const hip = Offset(100, 112);
    const standingFoot = Offset(100, 182);
    const liftedKnee = Offset(132, 138);
    const liftedFoot = Offset(120, 164);
    const leftHand = Offset(58, 70);
    const rightHand = Offset(142, 70);

    _line(canvas, limb, shoulder, hip); // 몸통
    _line(canvas, limb, hip, standingFoot); // 지지 다리
    _line(canvas, limb, hip, liftedKnee); // 든 다리 허벅지
    _line(canvas, limb, liftedKnee, liftedFoot); // 든 다리 종아리
    _line(canvas, limb, shoulder, leftHand); // 왼팔
    _line(canvas, limb, shoulder, rightHand); // 오른팔

    canvas.drawCircle(const Offset(100, 44), _headRadius, head);
  }

  @override
  bool shouldRepaint(covariant _StickFigurePainter oldDelegate) =>
      oldDelegate.pose != pose;
}
