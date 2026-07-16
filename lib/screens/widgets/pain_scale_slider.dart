import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/pain_utils.dart';

/// 오늘 햄스트링 통증 정도(0~10, NRS 척도)를 입력받는 슬라이더.
class PainScaleSlider extends StatefulWidget {
  final int initialValue;
  final ValueChanged<int> onChanged;

  const PainScaleSlider({
    super.key,
    this.initialValue = 0,
    required this.onChanged,
  });

  @override
  State<PainScaleSlider> createState() => _PainScaleSliderState();
}

class _PainScaleSliderState extends State<PainScaleSlider> {
  late int _value = widget.initialValue;

  @override
  Widget build(BuildContext context) {
    final color = PainUtils.colorFor(_value);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$_value',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(width: 8),
            Text('/ 10', style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
        Text(
          PainUtils.labelFor(_value),
          textAlign: TextAlign.center,
          style: TextStyle(color: color, fontWeight: FontWeight.w600),
        ),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: color,
            thumbColor: color,
            overlayColor: color.withValues(alpha: 0.2),
            inactiveTrackColor: AppColors.divider,
          ),
          child: Slider(
            value: _value.toDouble(),
            min: 0,
            max: 10,
            divisions: 10,
            label: '$_value',
            onChanged: (v) {
              setState(() => _value = v.round());
              widget.onChanged(_value);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('안 아픔', style: Theme.of(context).textTheme.bodyMedium),
              Text('최악의 통증', style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
