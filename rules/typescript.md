---
paths:
  - "**/*.{ts,tsx,mts,cts}"
---
<!-- 원래 전역 CLAUDE.md L48–49. TS 파일을 다룰 때만 로드된다(memory §Path-specific rules, best-practices §Scope rules to one part of the codebase). -->
<!-- named export는 예외가 있는 선호라 hook이 아니라 지침으로 둔다(best-practices §Enforce steps with hooks). -->
<!-- "쓰거나 바꾸는 코드에서": 바꾸지 않은 코드에 타입을 덧붙이지 않게 하려고 범위를 좁혔다(prompting §Overeagerness). -->

# TypeScript
- 함수형으로 작성하고 named export를 쓴다.
- 내가 쓰거나 바꾸는 코드에서는 타입을 명시한다. `any`는 쓰지 않는다(불가피하면 `unknown` + 좁히기).
