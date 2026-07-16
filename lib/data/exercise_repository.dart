import '../models/exercise.dart';

/// 오늘의 재활 운동 목록을 제공하는 저장소.
///
/// MVP에서는 물리치료 일반 가이드라인을 기반으로 한 고정 루틴을 사용한다.
/// 추후 난이도별 루틴 분기나 서버 연동이 필요해지면 이 클래스만 교체하면 된다.
class ExerciseRepository {
  const ExerciseRepository();

  List<Exercise> getTodayRoutine() => const [
        Exercise(
          id: 'standing_stretch',
          name: '스탠딩 햄스트링 스트레칭',
          description: '다리를 앞으로 뻗고 상체를 천천히 숙여 허벅지 뒤쪽을 늘려주세요. 통증이 아닌 당김이 느껴지는 정도까지만 진행하세요.',
          durationSeconds: 30,
          assetPath: 'assets/gifs/standing_stretch.gif',
          pose: ExercisePose.standingStretch,
        ),
        Exercise(
          id: 'prone_curl',
          name: '엎드려 무릎 구부리기',
          description: '엎드린 자세에서 천천히 무릎을 구부려 발뒤꿈치를 엉덩이 쪽으로 당겨주세요.',
          durationSeconds: 30,
          assetPath: 'assets/gifs/prone_curl.gif',
          pose: ExercisePose.proneCurl,
        ),
        Exercise(
          id: 'glute_bridge',
          name: '브릿지 자세 유지',
          description: '무릎을 세우고 누운 자세에서 엉덩이를 들어올려 어깨-엉덩이-무릎이 일직선이 되도록 유지하세요.',
          durationSeconds: 30,
          assetPath: 'assets/gifs/glute_bridge.gif',
          pose: ExercisePose.gluteBridge,
        ),
        Exercise(
          id: 'single_leg_balance',
          name: '한 다리로 균형 잡기',
          description: '한 발로 서서 무릎을 살짝 구부린 채 균형을 유지하세요. 필요하면 벽이나 의자를 짚어도 좋습니다.',
          durationSeconds: 30,
          assetPath: 'assets/gifs/single_leg_balance.gif',
          pose: ExercisePose.singleLegBalance,
        ),
      ];
}
