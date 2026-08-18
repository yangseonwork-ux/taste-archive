# Home Personalized UX Writing

- 상태: Version 2 구현 반영 완료
- 작성일: 2026-08-18
- 적용 위치: 홈 화면 상단 인사 영역
- 현재 구현 상태: UI와 분리된 선택 서비스, 최근 노출 이력, 홈 UI에 반영됨

## Writing principles

문구는 `로컬 시간대 인사 → 관찰된 취향 → 부담 없는 다음 행동` 순서로 구성한다.

- 친절하고 차분한 톤을 유지한다.
- 사용자의 실제 기록에 근거한 Flavor, Texture, 조합, Loved, Want to Make, Made 행동을 활용한다.
- 데이터가 적을 때는 취향을 단정하지 않는다. `좋아해요`보다 `최근 기록에서 자주 보였어요`처럼 표현한다.
- 다음 행동은 명령하지 않고 `살펴보세요`, `남겨봐도 좋아요`, `마음이 내킬 때`처럼 부드럽게 제안한다.
- 사용자가 요리하지 않아도 충분히 의미 있는 문구를 우선한다.
- 같은 문구가 연속 노출되지 않도록 최근 3~5회 노출된 문구를 후보에서 제외한다.

## Selection priority

문구 후보는 다음 순서로 선택한다.

1. 최근 행동: 오늘 기록, 최근 Loved, Made, Want to Make
2. 신뢰할 수 있는 취향 조합: Flavor, Texture, Favorite Combination
3. 로컬 시간대
4. 데이터가 부족할 때 사용하는 기본 문구

## Morning — 05:00~11:29

1. **Good morning!**<br>
   오늘은 어떤 맛의 순간을 간직하고 싶나요?

2. **A fresh morning**<br>
   상큼한 맛을 좋아하는 당신에게 잘 어울리는 아침이에요.

3. **Good morning!**<br>
   부드럽고 크리미한 한입으로 천천히 시작해볼까요?

4. **Start with a little crunch**<br>
   바삭한 식감이 기분 좋은 리듬을 만들어줄지도 몰라요.

5. **Your kind of morning**<br>
   커피와 고소한 맛의 조합을 자주 좋아했어요. 오늘의 한잔도 남겨보세요.

6. **Fresh, creamy, and easy**<br>
   과일과 요거트처럼 가벼운 조합이 잘 어울리는 아침이에요.

7. **Another morning to remember**<br>
   당신의 Taste Archive에는 아침의 맛이 차곡차곡 쌓이고 있어요.

8. **A familiar favorite**<br>
   최근 좋아했던 토스트처럼 편안한 맛으로 시작해도 좋아요.

9. **What are you sipping today?**<br>
   오늘 아침의 음료에서는 어떤 맛이 가장 먼저 느껴지나요?

10. **A small morning idea**<br>
    저장해둔 간단한 아침 메뉴를 오늘 가볍게 만들어볼 수도 있어요.

## Lunch — 11:30~14:29

11. **How does lunch feel today?**<br>
    오늘의 점심에서 마음에 든 맛을 하나 발견해보세요.

12. **A light lunch moment**<br>
    깔끔하고 가벼운 맛을 좋아하는 당신에게 어울리는 시간이에요.

13. **Something savory?**<br>
    최근에는 깊고 짭짤한 맛에 마음이 자주 머물렀어요.

14. **A little heat for lunch**<br>
    기분 좋은 매콤함이 당긴다면 오늘의 강도를 기록해보세요.

15. **Fresh with a little crunch**<br>
    상큼함과 바삭함이 함께 있는 메뉴를 탐색해보면 어떨까요?

16. **Your noodle mood**<br>
    면 요리에서 좋아했던 맛과 식감이 조금씩 선명해지고 있어요.

17. **A café taste worth keeping**<br>
    오늘 카페에서 만난 작은 맛의 순간도 충분히 기록할 만해요.

18. **Notice one good detail**<br>
    점심을 먹으며 특히 좋았던 향이나 식감 하나만 남겨보세요.

19. **You loved something like this**<br>
    최근 마음에 들었던 맛과 닮은 점을 오늘 점심에서도 찾아보세요.

20. **If you feel like making something**<br>
    지금 가능한 시간에 맞는 간단한 메뉴가 저장되어 있어요.

## Afternoon — 14:30~17:29

21. **A little taste break**<br>
    잠시 쉬어가며 지금 생각나는 맛을 기록해도 좋아요.

22. **Something gently sweet?**<br>
    당신은 진한 단맛보다 편안하게 이어지는 달콤함을 자주 좋아했어요.

23. **A bright afternoon bite**<br>
    상큼한 맛이 오후의 분위기를 가볍게 바꿔줄지도 몰라요.

24. **A chewy little pause**<br>
    쫀득한 식감이 생각나는 오후라면 새로운 간식을 찾아보세요.

25. **Your afternoon pairing**<br>
    커피와 크리미한 맛은 당신이 자주 저장한 조합이에요.

26. **Your dessert taste is taking shape**<br>
    좋아하는 디저트의 공통점이 조금씩 보이기 시작했어요.

27. **Small bites tell a story**<br>
    자주 찾는 간식에도 당신의 취향이 선명하게 담겨 있어요.

28. **A fruit-forward afternoon**<br>
    오늘은 좋아하는 과일 맛을 조금 다른 식감으로 만나볼까요?

29. **Anything taste especially good today?**<br>
    거창하지 않아도 괜찮아요. 기억하고 싶은 한입이면 충분해요.

30. **A small taste discovery**<br>
    익숙한 취향과 살짝 다른 조합 하나를 준비했어요.

## Evening — 17:30~21:29

31. **Good evening!**<br>
    오늘 하루에서 가장 기억에 남는 맛은 무엇이었나요?

32. **Something warm and familiar**<br>
    편안한 맛이 필요한 저녁이라면 익숙한 취향부터 살펴보세요.

33. **A richer evening mood**<br>
    진하고 부드러운 맛이 잘 어울리는 저녁이에요.

34. **Savory with a crisp finish**<br>
    짭짤함과 바삭함은 당신이 만족한 기록에서 자주 만난 조합이에요.

35. **You made something worth remembering**<br>
    직접 만든 음식에서 좋았던 점을 한 줄만 남겨볼까요?

36. **Maybe one more time**<br>
    다시 만들고 싶다고 남긴 음식이 있어요. 오늘 조금 다르게 시도해도 좋아요.

37. **A small cooking possibility**<br>
    15분 안에 만들 수 있는 저장 메뉴가 있어요. 마음이 내킬 때 살펴보세요.

38. **You have time for something good**<br>
    30분 정도로 완성할 수 있는 메뉴 중 취향에 가까운 것을 골라봤어요.

39. **Keep dinner simple**<br>
    재료와 도구가 적은 메뉴부터 편안하게 시작해도 충분해요.

40. **Make it a little more yours**<br>
    좋아하는 맛을 중심으로 저장한 레시피를 가볍게 변형해보세요.

## Late night — 21:30~04:59

41. **A quiet taste to end the day**<br>
    오늘 좋았던 맛을 잊기 전에 가볍게 남겨보세요.

42. **One taste saved today**<br>
    오늘의 맛 한 장면이 Archive에 잘 담겼어요.

43. **Today had a lot of flavor**<br>
    오늘 남긴 기록들이 당신의 취향을 조금 더 또렷하게 만들었어요.

44. **Something calm and warm**<br>
    차분한 향과 따뜻한 한잔이 어울리는 밤이에요.

45. **Maybe not just sweet**<br>
    단맛보다 상큼함이나 식감이 더 중요했는지 천천히 살펴보세요.

## Taste and activity state

46. **Your taste starts here**<br>
    좋아하는 음식 하나만 남겨도 취향 발견이 시작돼요.

47. **A pattern is beginning**<br>
    몇 번의 기록만으로도 좋아하는 맛의 힌트가 보이기 시작했어요.

48. **Your taste is evolving**<br>
    최근에는 이전보다 Fresh한 맛을 더 자주 선택하고 있어요.

49. **A new favorite, perhaps?**<br>
    평소와 다른 조합을 좋아했어요. 비슷한 맛을 조금 더 만나볼까요?

50. **Welcome back**<br>
    그동안 만난 맛 중 아직 기억나는 순간부터 천천히 이어가세요.

## Implementation notes for the next home iteration

- 기기 로컬 시간대를 사용해 시간 구간을 계산한다.
- Taste Profile의 점수와 최소 표본 수를 함께 확인한 뒤 개인화 문구를 노출한다.
- 태그명이 들어가는 문구는 실제 Flavor/Texture 표시 이름으로 치환할 수 있게 템플릿화한다.
- 문구 선택 로직은 홈 UI와 분리해 테스트 가능한 서비스로 구현한다.
- 선택 결과에는 문구 ID와 선택 이유를 포함해 중복 방지와 향후 분석에 사용한다.
- 데이터가 없거나 계산에 실패하면 1, 11, 21, 31, 41, 46번과 같은 안전한 기본 문구로 돌아간다.
