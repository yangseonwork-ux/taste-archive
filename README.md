# Taste Archive

좋았던 맛의 순간을 모으며 자신의 취향을 발견하고, 만들고 싶은 음식은 현재의 시간과 요리 수준에 맞게 이어주는 Flutter 앱입니다.

## V1 경험

- 취향 태그와 행동 중심 Cooking Level 온보딩
- 사진, Flavor, Texture, 출처, 메모, Loved를 포함한 Taste 기록·수정·삭제
- 최근 기록, Taste Insight, Want to Make, 개인화 추천이 있는 홈
- 검색과 카테고리 필터를 제공하는 저장 탭
- 추천 이유가 드러나는 취향 기반 탐색
- 조리 시간과 요리 수준을 고려한 레시피 추천 및 상세
- Want to Make와 Made It 기록
- 누적된 기록에서 계산되는 Taste Profile
- 기기 내 데이터와 사용자 사진 영구 저장

## 디자인 시스템

- App background: `#F3F3F0`
- Surface: `#FFFFFF`
- Secondary surface: `#F8F8F6`
- Border: `#E2E1DD`
- Primary / Tomato Clay: `#C65A46`
- 영문: Montserrat
- 한글: Pretendard
- 모든 텍스트는 12sp 이상
- 기본 카드의 Flavor Tag는 Neutral + Dot, 선택·필터·Profile은 Three Families를 사용합니다.

## 구조

```text
lib/
  app/          앱 진입과 화면 게이트
  core/         테마, 공용 위젯, 로컬 이미지 저장
  data/         Mock data와 로컬 repository 구현
  domain/       모델, repository 계약, 순수 계산 서비스
  features/     화면 단위 기능
  state/        앱 상태와 의존성 전달
```

UI는 `TasteRepository` 인터페이스를 통해서만 저장소를 사용합니다. 현재 구현은 `SharedPreferences` 기반 JSON 저장소이며, 향후 Firebase나 Supabase 구현체로 교체할 수 있습니다. Taste Profile과 추천 엔진은 UI 밖의 순수 서비스로 분리되어 있습니다.

## 실행

Flutter 3.24.5 이상 환경에서:

```bash
flutter pub get
flutter run
```

검증:

```bash
flutter analyze
flutter test
```

## 배포

- 최신 버전: https://yangseonwork-ux.github.io/taste-archive/
- v1.0.0 고정 버전: https://yangseonwork-ux.github.io/taste-archive/v1.0.0/
- 전체 버전 목록: https://yangseonwork-ux.github.io/taste-archive/versions/
- GitHub Release: https://github.com/yangseonwork-ux/taste-archive/releases/tag/v1.0.0
