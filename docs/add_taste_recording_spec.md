# Add Taste Recording Update Spec

- 상태: Version 2 구현 반영 완료
- 작성일: 2026-08-18
- 현재 구현 상태: 앱 코드와 로컬 저장 스키마 v2에 반영됨

## Scope

새로운 Taste를 기록하거나 기존 Taste를 수정하는 화면에 다음 변경을 적용한다.

- 음식 이름과 카테고리 입력은 현재 구조를 유지한다.
- 실제로 맛을 경험한 날짜 입력을 추가한다.
- Flavor와 Texture 선택 칩의 크기와 타이포그래피를 정리한다.
- Flavor의 기존 색상 체계는 유지한다.
- Texture 선택 상태는 중립적인 그레이 계열로 통일한다.

## Experience date

### Default behavior

- 새 기록을 시작하면 사용자의 기기 로컬 시간대를 기준으로 오늘 연·월·일을 자동 입력한다.
- 사용자가 날짜 입력 영역을 누르면 경험 날짜를 변경할 수 있다.
- 연도와 월은 필수다.
- 일은 선택 사항이다.
- 사용자는 일만 제거하고 연·월만 저장할 수 있다.

예시:

- 기본값: `2026년 8월 18일`
- 정확한 날짜를 모르는 경우: `2026년 8월`

### Suggested UI

**When was this?**<br>
맛을 경험한 시점을 선택해주세요.

`[2026년] [8월] [18일]`

- `오늘`을 선택하면 현재 로컬 날짜로 돌아간다.
- `정확한 날짜는 기억나지 않아요`를 선택하면 일만 제거한다.
- 연도와 월은 비워둘 수 없다.

### Data rules

앱에 기록을 작성한 시점과 실제 경험 날짜를 분리한다.

```text
createdAt
  기록을 앱에 생성한 정확한 시각

experienceDate
  year  required
  month required
  day   optional
```

- 날짜를 모르는 기록에 임의로 1일을 저장하지 않는다.
- 홈의 최근 기록은 기존처럼 `createdAt`을 기준으로 사용할 수 있다.
- 향후 월별 보기와 월별 취향 분석은 `experienceDate.year`와 `experienceDate.month`를 기준으로 한다.
- 기록 수정 화면에서도 기존 경험 날짜를 변경하거나 일만 제거할 수 있어야 한다.

## Choice chip shared layout rules

Flavor와 Texture는 다음 레이아웃과 타이포그래피 규칙을 공유한다.

- 선택 전후의 외부 크기를 동일하게 유지한다.
- 현재 선택 후 칩의 여백과 크기를 공통 기준으로 사용한다.
- 최소 높이: 44px
- 글자 크기: 14sp
- 글자 굵기: Bold 700
- 텍스트 가로·세로 중앙 정렬
- 선택 전후 동일한 글자 크기와 굵기 유지
- 선택할 때 칩의 폭을 변경하는 check 아이콘을 추가하지 않는다.
- 선택 여부는 접근성 semantics에도 전달한다.

공용 컴포넌트는 크기, padding, 타이포그래피, 정렬과 탭 동작을 공유하되 Flavor와 Texture의 색상 variant를 지원한다.

## Flavor choice chips

- 기존 Three Families 색상 체계를 유지한다.
- Flavor 그룹을 구분하는 기존 선택 배경색과 시각 언어를 변경하지 않는다.
- 선택 전후 크기만 동일하게 고정한다.
- 텍스트를 14sp, Bold 700, 중앙 정렬로 통일한다.
- 기존 Flavor 색상이 Texture의 그레이 선택 색상으로 대체되지 않도록 한다.

## Texture choice chips

- Flavor와 동일한 크기, padding, 타이포그래피, 중앙 정렬 규칙을 적용한다.
- 현재 흐리게 보이는 텍스트를 Flavor와 동일한 기본 텍스트 명도로 통일한다.
- 선택 전 배경: White `#FFFFFF`
- 선택 전 테두리: Border `#E2E1DD`
- 선택 후 배경: Soft Gray `#E7E7E3`
- 선택 후 테두리: `#B8B7B2`
- 텍스트: `#2D2A27`
- Texture는 새로운 Flavor 계열 색상을 추가하지 않고 중립적인 그레이 상태로 표현한다.

## Add Taste field order

1. 음식 사진
2. 음식 이름
3. 카테고리
4. 경험한 날짜
5. Flavor
6. Texture
7. 발견 장소·출처
8. 메모
9. Loved

## Acceptance criteria for implementation

- 새 기록에서 현재 로컬 날짜가 자동으로 표시된다.
- 연·월은 항상 존재하고 일은 제거할 수 있다.
- `createdAt`과 경험 날짜가 서로 덮어쓰이지 않는다.
- Flavor 선택 색상은 기존 색상을 유지한다.
- Texture 선택 배경은 Soft Gray로 표시된다.
- Flavor와 Texture 텍스트는 모두 14sp, Bold 700이다.
- 모든 칩 텍스트가 중앙 정렬된다.
- 어떤 칩도 선택 전후에 크기나 주변 칩의 위치가 바뀌지 않는다.
