---
paths:
  - "**/*.spec.ts"
  - "**/*.test.ts"
  - "**/e2e/**"
  - "**/test/**"
  - "**/tests/**"
  - "**/specs/**"
  - "**/pageobjects/**"
  - "**/screens/**"
  - "**/wdio.conf.*"
  - "**/playwright.config.*"
---
<!-- 원래 전역 CLAUDE.md L58–62. 테스트 관련 파일을 다룰 때만 로드된다(memory §Path-specific rules). 사용자 rule의 패턴은 세션의 기본 작업 디렉터리 기준이다. -->
<!-- 성능 수치 보고 규칙(원래 L63)은 파일을 열지 않고 보고할 때도 필요해서 전역 CLAUDE.md '사실·숫자·근거'에 남겼다. -->
<!-- 마지막 줄 근거: prompting §Avoid focusing on passing tests and hardcoding -->

# 테스트 자동화
- 셀렉터: accessibility id / test id → role·text → XPath(최후, 이유를 주석으로)
- 고정 sleep을 쓰지 않는다. 상태 기반 대기를 쓴다.
- 테스트는 서로 독립적이어야 한다. 순서·공유 상태에 의존하지 않는다.
- Page/Screen Object로 셀렉터와 동작을 분리한다. 플랫폼 차이는 한 곳에 모은다.
- flaky는 retry나 대기 시간부터 늘리지 않는다: 재현 조건 → 원인 후보(타이밍/셀렉터/데이터/환경) → 선택 → 여러 번 반복 실행한 결과로 판단
- 테스트를 통과시키려고 테스트·기대값·대기 조건을 바꾸지 않는다. 테스트가 틀렸다고 보이면 고치기 전에 근거와 함께 알린다. — 테스트는 정답을 정하는 게 아니라 확인하는 장치다.
