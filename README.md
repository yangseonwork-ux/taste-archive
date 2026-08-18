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
- 선택형 Google·이메일 계정과 여러 기기 클라우드 동기화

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
  core/         설정, 테마, 공용 위젯, 로컬·클라우드 이미지 표시
  data/         Mock data와 로컬/Supabase repository 구현
  domain/       모델, repository·인증·동기화 계약, 순수 계산 서비스
  features/     화면 단위 기능
  state/        Taste 상태, 계정 상태, 동기화 상태와 의존성 전달
```

기록 변경은 먼저 `SharedPreferences` 기반 로컬 저장소에 반영됩니다. 로그인한 경우 `SyncController`가 동일한 데이터를 Supabase에 비동기로 동기화하며, 클라우드 오류가 로컬 저장을 되돌리지 않습니다. 인증과 클라우드 저장은 각각 `AuthGateway`, `CloudArchiveStore` 계약 뒤에 있어 UI와 공급자 SDK가 직접 결합되지 않습니다. Taste Profile과 추천 엔진도 UI 밖의 순수 서비스로 분리되어 있습니다.

## Supabase 계정과 동기화

- 계정은 선택 사항입니다. 로그인하지 않아도 기록, 탐색, 추천 기능을 모두 사용할 수 있습니다.
- Google 또는 이메일과 비밀번호로 가입·로그인하며, 세션은 Supabase SDK가 기기에 복원합니다.
- 첫 로그인에서는 기기의 기록과 해당 계정의 클라우드 기록을 ID 기준으로 병합합니다.
- 이후 변경은 로컬 저장 성공 후 자동 업로드되며, 마이페이지의 `Account & Sync`에서 상태 확인과 수동 동기화가 가능합니다.
- Taste 데이터는 사용자별 한 행으로 저장되고, 사진은 비공개 `taste-images` 버킷에 저장됩니다.
- 데이터와 사진 모두 RLS 정책으로 로그인한 본인의 경로만 접근할 수 있습니다. `service_role` 키는 앱에 사용하지 않습니다.

현재 원격 스키마와 동일한 마이그레이션은 [`supabase/migrations/20260814012801_create_taste_archive_sync.sql`](supabase/migrations/20260814012801_create_taste_archive_sync.sql)에 있습니다.

다른 Supabase 프로젝트를 사용할 때는 빌드 시 공개 설정을 교체할 수 있습니다.

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY \
  --dart-define=SUPABASE_EMAIL_REDIRECT_URL=http://localhost:4173/
```

Supabase Dashboard의 **Authentication → URL Configuration**에는 실제 배포 주소와 로컬 개발 주소를 Redirect URL로 허용해야 이메일 확인 후 앱으로 돌아올 수 있습니다. 현재 기본 배포 주소는 `https://yangseonwork-ux.github.io/taste-archive/`입니다.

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
- v1.2.0 고정 버전: https://yangseonwork-ux.github.io/taste-archive/v1.2.0/
- v1.1.0 고정 버전: https://yangseonwork-ux.github.io/taste-archive/v1.1.0/
- v1.0.0 고정 버전: https://yangseonwork-ux.github.io/taste-archive/v1.0.0/
- 전체 버전 목록: https://yangseonwork-ux.github.io/taste-archive/versions/
- 최신 GitHub Release: https://github.com/yangseonwork-ux/taste-archive/releases/tag/v1.2.0
