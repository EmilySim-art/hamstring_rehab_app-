/// 운동 자세 종류. 실제 GIF 애셋이 없을 때 보여줄 스틱 피겨 일러스트를 고르는 데 사용한다.
enum ExercisePose {
  standingStretch,
  proneCurl,
  gluteBridge,
  singleLegBalance,
}

/// 재활 운동 한 개를 나타내는 모델
class Exercise {
  final String id;
  final String name;
  final String description;

  /// 이 운동을 유지/반복하는 시간 (초). 타이머 화면에서 카운트다운으로 사용된다.
  final int durationSeconds;

  /// 운동 시연 GIF/이미지 애셋 경로. 실제 파일은 assets/gifs/ 에 추가한다.
  /// 파일이 아직 없다면 [pose]에 해당하는 스틱 피겨 일러스트로 대체 표시된다.
  final String assetPath;

  /// 애셋 로드에 실패했을 때 그릴 자세 일러스트
  final ExercisePose pose;

  const Exercise({
    required this.id,
    required this.name,
    required this.description,
    required this.durationSeconds,
    required this.assetPath,
    required this.pose,
  });
}
