# 공식 문서 정독 3 — Prompting best practices (Claude Platform Docs)

## 읽기 기록

| 항목 | 값 |
| - | - |
| URL | https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices (본문은 `.md` 버전, 같은 주소 + `.md`로 읽음) |
| 읽은 날짜 | 2026-11-30 |
| 읽은 방법 | 앱 내장 브라우저 `navigate` → `get_page_text(max_chars=90000)`. 결과(81,619자)가 도구 출력 한도를 넘어 파일로 저장됨 → 본문을 scratchpad로 추출 → Read 도구로 1–310, 310–599, 600–909, 910–1212행 네 번에 나눠 **전 행** 읽음. 도구가 "서브에이전트에 맡기라"고 안내했지만 과제 규칙에 따라 맡기지 않음 |
| 전체 글자 수 | 79,441자 (`.md` 페이지 `document.body.innerText.length`, 1,209행) |
| 읽은 글자 수 | 79,440자 (`get_page_text` 결과에서 도구 머리말 148자를 뺀 본문) |
| 차이 | 1자. 앞의 두 문서와 같은 패턴(끝 개행). 마지막 줄 `</CardGroup>`까지 확인. 잘림·요약 대체 없음 |
| 섹션 수 대조 | `.md` 코드 블록 밖 제목 42개(H2 10, H3 29, H4 3). `.md`에는 H1이 없고 제목은 frontmatter `title`에 있음. HTML 페이지의 "Table of contents" 목차 링크 39개 = H2+H3 39개와 **일치**(목차는 H4를 보여 주지 않음). H4 3개는 HTML 본문에서 H4로 확인 |
| 섹션이 아닌 제목 | HTML 본문에는 H3로 렌더링되는 접이식 예시(Accordion) 제목 11개가 더 있다. 목차에 없으므로 섹션 목록에서는 빼고 해당 섹션 요약 안에서 다룸. 페이지 하단 사이트 공통 꼬리말 H3 7개(Solutions, Partners 등)도 본문이 아니라 제외 |
| 성격 | API 시스템 프롬프트 작성용 가이드. Claude Code의 CLAUDE.md는 시스템 프롬프트가 아니라 사용자 메시지로 전달된다(문서 1 §Claude isn't following my CLAUDE.md). 그래서 이 문서의 기법이 CLAUDE.md에 그대로 들어맞는지는 문서가 직접 말하지 않음 |
| 읽지 않은 것 | §Model-specific guidance가 "먼저 읽으라"고 한 모델별 페이지(예: Prompting Claude Opus 5.5)는 이번 과제 범위 밖이라 읽지 않음 |

전역 지침 기준 파일: `C:\vibe\claude-config\CLAUDE.md` (74행, SHA256 `726409053EA34106943273AE76F913728799D5154E6B0B03224A367E1FB640BC`). "L12"는 이 파일의 행 번호.

## 섹션 제목 전체 (원래 순서, 페이지 제목 1 + 본문 제목 42 = 43개)

0. (제목) Prompting best practices
1. (H2) Model-specific guidance
2. (H2) General principles
3. (H3) Be clear and direct
4. (H3) Add context to improve performance
5. (H3) Use examples effectively
6. (H3) Structure prompts with XML tags
7. (H3) Give Claude a role
8. (H3) Long context prompting
9. (H3) Model self-knowledge
10. (H2) Output and formatting
11. (H3) Communication style and verbosity
12. (H3) Control the format of responses
13. (H3) LaTeX output
14. (H3) Document creation
15. (H3) Migrating away from prefilled responses
16. (H2) Tool use
17. (H3) Tool usage
18. (H3) Optimize parallel tool calling
19. (H2) Thinking and reasoning
20. (H3) Overthinking and excessive thoroughness
21. (H3) Leverage thinking and interleaved thinking capabilities
22. (H2) Agentic systems
23. (H3) Long-horizon reasoning and state tracking
24. (H4) Context awareness and multiwindow workflows
25. (H4) Workflows across multiple context windows
26. (H4) State management best practices
27. (H3) Balancing autonomy and safety
28. (H3) Payments, account numbers, and financial records
29. (H3) Research and information gathering
30. (H3) Subagent orchestration
31. (H3) Chain complex prompts
32. (H3) Reduce file creation in agentic coding
33. (H3) Overeagerness
34. (H3) Avoid focusing on passing tests and hardcoding
35. (H3) Minimizing hallucinations in agentic coding
36. (H2) Capability-specific tips
37. (H3) Improved vision capabilities
38. (H3) Frontend design
39. (H3) Medication dosing
40. (H2) Migration considerations
41. (H3) Migrating to Claude Sonnet 5.5
42. (H2) Next steps

접이식 예시 제목 11개(섹션 아님, 소속 섹션): Example: Creating an analytics dashboard(3), Example: Formatting preferences(4), Example multidocument structure(8), Example quote extraction(8), Controlling output formatting·Eliminating preambles·Avoiding bad refusals·Continuations·Context hydration and role consistency(15), Example: Explicit instructions(17), Example: State tracking(26).

## 섹션별 요약과 전역 지침 관련성

### 0. Prompting best practices (도입부)
- 현재 Claude 모델들(Fable·Mythos 5.x, Opus 5.5 등)용 프롬프트 엔지니어링 참고서. 구성은 모델별 안내 → 모든 모델 공통 기법 → 이전 세대에서 옮겨 올 때 고려 사항.
- **관련 있음(범위)**: 전역 지침도 "Claude에게 주는 지속 프롬프트"이므로 공통 기법이 참고가 된다. 다만 API 시스템 프롬프트 기준 문서라는 점은 위 "성격"에 적음.

### 1. Model-specific guidance
- 모델마다 프롬프트 페이지가 따로 있고, 자기 모델 페이지를 먼저 읽으라고 한다. 표에 모델별 차이 항목(effort 보정, 긴 작업 마무리, 진행 상황 알림, 서브에이전트 위임, 과잉 검증 등)을 나열.
- **관련 있음(간접)**: 이 세션 모델은 Opus 5.5. 해당 페이지("effort 보정, thinking 비활성 전제 프롬프트, 진행 알림, safeguard 거절, 복잡한 시각 입력")를 읽지 않았으므로, 전역 지침이 이 모델에 맞는지는 **확인 필요**.

### 2. General principles
- 이 절의 기법은 현재 모델 전반에 적용된다. 특정 모델 이름이 붙은 기법은 그 모델에서 측정된 것이니 다른 모델에 쓰기 전에 자기 평가로 다시 확인하라.
- **관련 있음(읽는 법)**: 아래 섹션 중 "Opus 4.6에서", "Opus 5에서"처럼 모델이 붙은 조언은 이 세션 모델에 그대로 적용할 근거가 약하다는 단서.

### 3. Be clear and direct
- 명확하고 명시적인 지시에 잘 반응한다. 작업이 엄밀히 요구하는 것보다 더 원하면 추론에 기대지 말고 명시적으로 요청하라. Claude를 규범과 워크플로를 모르는 유능한 신입으로 생각하라.
- 핵심 시험: 맥락이 거의 없는 동료에게 보여 줘서 헷갈리면 Claude도 헷갈린다. 출력 형식·제약을 구체적으로, 순서·완결성이 중요하면 번호 목록으로. 예시(대시보드): "가능한 많은 기능을 넣어라"처럼 범위를 명시.
- **관련 있음**: L22(목표·맥락·형식·규칙·완료 기준)와 같은 방향. "동료 시험"은 L55(3개월 뒤 처음 보는 사람 기준)와 비슷한 발상. 반대로 "더 원하면 명시하라"는 L11(요청하지 않은 곳은 그대로)과 짝을 이루는 원칙(Claude는 기본적으로 범위를 좁게 본다).

### 4. Add context to improve performance
- 지시의 **이유**(왜 중요한지)를 함께 주면 목표를 더 잘 이해해 더 맞춤한 응답을 한다. 예: "말줄임표 금지" 대신 "음성 합성이 읽지 못하므로 말줄임표 금지". Claude는 설명에서 일반화한다.
- **관련 있음(핵심)**: 전역 지침의 규칙 대부분(L7–14, L41–45, L58–63)은 이유 없이 행동만 적혀 있다. 예외는 L37(바뀌는 정보라서 조회), L74(틀린 답보다 낫다), L62(retry부터 늘리지 않는다 → 절차만 있고 이유는 없음). 이 섹션 기준으로는 "빠진 것".

### 5. Use examples effectively
- 예시(few-shot)는 형식·어조·구조를 잡는 가장 확실한 방법 중 하나. 관련 있고, 다양하고(엣지 케이스 포함, 의도치 않은 패턴을 배우지 않게), `<example>` 태그로 구조화. 3–5개 권장.
- **관련 있음(약)**: 전역 지침에 예시는 L23(용어 정의 예), L13(대상 작업 예)처럼 괄호 안 짧은 예뿐이다. 보고 형식(L72)에 예시가 없다. 단, 예시를 넣으면 길이가 늘어나므로 문서 1·2의 "짧게 유지"와 저울질이 필요(문서 간 긴장, 종합 문서에 기록).

### 6. Structure prompts with XML tags
- 지시·맥락·예시·입력이 섞인 복잡한 프롬프트는 XML 태그로 감싸면 오해가 줄어든다. 태그 이름은 일관되고 설명적으로, 위계가 있으면 중첩.
- **관련 없음(직접)**: 전역 지침은 지시만 있는 문서이고, 문서 1(§Write effective instructions)은 CLAUDE.md에 마크다운 제목·글머리표 구조를 권한다. 섞인 입력이 없으므로 XML의 이점이 작다(내 판단).

### 7. Give Claude a role
- 시스템 프롬프트에 역할을 한 문장만 줘도 행동과 어조가 집중된다(API 예제 코드 8개 언어).
- **관련 있음(약)**: L3–4는 Claude의 역할("도구")과 사용자의 역할("총괄")을 정한다. L18은 사용자 역할. 다만 이 섹션의 역할은 "Claude가 무슨 전문가인가"에 가깝고, L3–4는 권한 분담 선언이라 성격이 다르다.

### 8. Long context prompting
- 2만 토큰 이상 입력: 긴 자료는 위에, 질문·지시는 아래에(테스트에서 응답 품질 최대 30% 향상). 여러 문서는 `<document>`·`<source>` 태그. 긴 문서 작업은 관련 부분을 먼저 인용하게 하면 나머지를 무시하고 집중한다.
- **관련 있음**: L34(요약·분석 문장에 근거)와 "먼저 인용 → 그다음 분석" 기법은 같은 방향. 다만 전역 지침은 근거를 **결과에 붙이라**고 하고, 문서는 작업 **전에** 인용을 뽑게 한다는 차이가 있다.

### 9. Model self-knowledge
- 앱에서 Claude가 자신을 바르게 소개하거나 모델 문자열을 쓰게 하는 예시 문장.
- **관련 없음**.

### 10. Output and formatting
- 출력과 형식 관련 하위 섹션의 묶음 제목(본문 없음).
- **관련 있음(묶음)**: 하위 섹션 참조.

### 11. Communication style and verbosity
- 최신 모델은 더 직접적이고 사실 기반(자화자찬 없는 진행 보고), 덜 장황하다. 도구 호출 뒤 요약을 건너뛸 수 있으니 보고를 원하면 요청하라. Opus 5는 예외로 기본 응답이 길어 간결함을 명시하라고 하고, Fable 5.1은 반대로 진행 글이 적다.
- **관련 있음**: L72(① 바꾼 것 ② 확인한 것 ③ 확인 못 한 것)는 "보고를 원하면 요청하라"에 해당하는 규칙으로 맞다.

### 12. Control the format of responses
- 형식을 잡는 법: (1) 하지 말 것 대신 할 것을 말하라, (2) XML 형식 표시, (3) 프롬프트 스타일을 원하는 출력 스타일에 맞추라(프롬프트에서 마크다운을 빼면 출력의 마크다운도 준다), (4) 자세한 형식 지침(과한 마크다운·글머리표를 피하는 예시 블록). Fable 5.1에서는 그 블록이 필요한 구조까지 누를 수 있다.
- **관련 있음**: (1) 기준으로 보면 L49("`any` 금지 → `unknown`+좁히기"), L59("sleep 금지 → 상태 기반 대기")는 대안을 함께 줘서 맞다. L44("요약하지 말고 원문 근거로")도 대안이 있다. (3) 기준으로는 전역 지침이 글머리표 위주라 출력도 글머리표 위주가 될 수 있다는 점이 있으나, 이 사용자는 형식화된 보고를 원하므로 문제로 보기 어렵다(내 판단).

### 13. LaTeX output
- 수식은 기본 LaTeX. 평문을 원하면 지시 예시.
- **관련 없음**.

### 14. Document creation
- 프레젠테이션·애니메이션·시각 문서를 첫 시도에 잘 만든다. 예시 프롬프트.
- **관련 없음**.

### 15. Migrating away from prefilled responses
- Claude 4.6부터 마지막 assistant 턴 prefill이 지원되지 않아 400 오류. 접이식 예시 5개로 대체법: 출력 형식은 structured outputs·enum 도구, 서두 제거는 직접 지시·XML·후처리, 부당한 거절은 user 메시지의 명확한 지시, 이어 쓰기는 user 메시지로 옮기기, 맥락 재주입은 user 턴 주입·도구·압축.
- **관련 없음**: API 기능. 전역 지침과 무관.

### 16. Tool use
- 도구 사용 하위 섹션 묶음 제목.
- **관련 있음(묶음)**.

### 17. Tool usage
- 정밀한 지시 따르기로 훈련되어 있어, "변경을 제안해 줄래?"라고 하면 실제로 바꾸지 않고 제안만 할 수 있다. 행동을 원하면 "바꿔라"라고. 기본값을 행동 쪽(`default_to_action`) 또는 신중한 쪽(`do_not_act_before_instructions`, 의도가 모호하면 정보·조사·추천을 먼저)으로 정하는 예시 블록. Opus 4.5/4.6은 시스템 프롬프트에 더 민감하므로 "CRITICAL: 반드시"를 평범한 말로 완화하라.
- **관련 있음(핵심)**: 전역 지침은 신중한 쪽 예시와 같은 방향이다. L7(모호하면 묻기), L10(계획 승인 후 시작), L29(바꾸기 전에 말하기), L41(원인 후보 먼저), L73(승인 전 미적용). 강조어 완화 조언은 L13 "반드시"에 해당하지만, 모델 이름(4.5/4.6)이 붙은 조언이라 이 세션 모델에 적용할지는 §2 기준으로 확인 필요.

### 18. Optimize parallel tool calling
- 독립적인 도구 호출을 병렬로 한다(검색 여러 개, 파일 여러 개 동시 읽기, bash 병렬). 프롬프트로 거의 100%까지 높이거나 줄일 수 있다(예시 블록 2개).
- **관련 없음(직접)**: 전역 지침에 병렬 규칙은 없음. Claude Code 시스템 프롬프트가 이미 비슷한 지시를 넣는다(이 세션의 시스템 지시로 관찰한 것, 문서 근거 아님).

### 19. Thinking and reasoning
- 생각·추론 하위 섹션 묶음 제목.
- **관련 있음(묶음)**.

### 20. Overthinking and excessive thoroughness
- Opus 4.6은 사전 탐색을 많이 하는 편이라, 예전 모델용 "더 꼼꼼히" 지시를 조정하라: 일괄 기본값 대신 조건부 지시, "애매하면 도구를 써라" 같은 과잉 지시 제거, effort를 낮추는 대안. 접근을 정하면 밀고 가라는 예시 문장. `budget_tokens`는 4.7 이후 400 오류, effort나 `max_tokens` 사용.
- **관련 있음(간접)**: 전역 지침에 "꼼꼼히" 류 일괄 지시는 거의 없다. L34 "가능하면 근거 2개 이상"은 조건부("가능하면")라 이 섹션 권고와 어긋나지 않는다.

### 21. Leverage thinking and interleaved thinking capabilities
- 4.6 이후 adaptive thinking(언제·얼마나 생각할지 스스로 결정). Opus 5.5 등은 thinking이 항상 켜져 있고 effort와 질문 복잡도로 조절. 마이그레이션 예제 코드 8개 언어.
- 팁: **손으로 쓴 단계별 계획보다 일반적 지시가 더 나은 추론을 낳는 경우가 많다**, 예시는 thinking과도 잘 맞는다, thinking이 꺼져 있으면 수동 CoT, **끝내기 전에 기준에 비추어 자가 점검을 요청**하라(코딩·수학에서 효과적). Opus 5는 예외로 지시 없이도 잘 검증하며 예전 검증 지시가 과잉 검증을 낳으니 지우라.
- **관련 있음(핵심)**: L71(끝내기 전 스스로 검토)은 "자가 점검" 기법과 같다. 다만 문서는 Opus 5에서 과잉 검증 위험을 명시하는데, 이 세션 모델 Opus 5.5에도 해당하는지는 이 페이지에 없음 → **확인 필요**. "단계별 계획보다 일반 지시"는 L28·L41·L62의 고정 절차와 긴장 관계(단, 문서의 말은 "추론" 방식에 대한 것이고, 작업 승인 절차와는 범위가 다름 — 내 해석).

### 22. Agentic systems
- 에이전트 시스템 하위 섹션 묶음 제목.
- **관련 있음(묶음)**.

### 23. Long-horizon reasoning and state tracking
- 최신 모델은 긴 작업에서 상태를 잘 추적하며, 한 번에 다 하지 않고 몇 가지씩 점진적으로 진행한다. 여러 컨텍스트 창에 걸쳐 상태를 저장하고 새 창에서 이어 갈 때 특히 드러난다.
- **관련 있음(약)**: L31(단계가 길면 단계마다 멈추고 중간 결과)과 점진적 진행이라는 점에서 같은 방향.

### 24. Context awareness and multiwindow workflows
- 남은 컨텍스트를 추적하는 "context awareness"는 Sonnet 4.5·Haiku 4.5만 있다. 압축이나 외부 파일 저장이 되는 하네스(예: Claude Code)라면 그 사실을 프롬프트에 알려 한도 근처에서 일을 일찍 끝내려 하지 않게 하라(예시 문장). memory tool과 잘 맞는다.
- **관련 있음(간접)**: L66(대화가 길면 `/compact` 제안)과 관련. Claude Code 자체가 자동 압축을 하므로(문서 2 §Change a default), 이 예시 문장을 전역 지침에 넣을 필요가 있는지는 문서가 말하지 않음.

### 25. Workflows across multiple context windows
- 여러 창에 걸친 작업: 첫 창은 틀(테스트·설정 스크립트) 만들기, 테스트를 구조화된 형식(`tests.json`)으로 추적하고 지우거나 고치지 말라고 강조, `init.sh` 같은 편의 도구, 압축 대신 새 창에서 파일시스템으로 상태를 다시 찾게 하는 선택지(시작 방법을 구체적으로 지시), UI 검증 도구, 컨텍스트를 끝까지 쓰도록 권장.
- **관련 있음(간접)**: 테스트 자동화 엔지니어인 사용자 맥락(L18)과 관련. "테스트를 지우거나 고치지 말라"는 규칙은 L57–63에 없다. 또 "새 창 + 파일로 상태 복원"은 문서 2 §Brainstorm with Claude first(SPEC.md 후 새 세션)와 같은 패턴.

### 26. State management best practices
- 구조화된 상태(테스트 결과·작업 상태)는 JSON, 진행 메모는 자유 텍스트, git으로 상태 추적·체크포인트, 점진적 진행을 명시 요청. 예시: `tests.json`과 `progress.txt`.
- **관련 있음(간접)**: L28의 "커밋" 단계는 git을 상태 기록으로 쓴다는 점에서 맞다. 진행 메모 파일 규칙은 전역 지침에 없다.

### 27. Balancing autonomy and safety
- 지침이 없으면 Opus 4.6은 파일 삭제·force push·외부 서비스 게시처럼 되돌리기 어렵거나 공유 시스템에 영향 주는 행동을 할 수 있다. 예시 블록: 로컬·되돌릴 수 있는 행동은 권장, 되돌리기 어렵거나 공유 시스템·파괴적 행동은 먼저 묻기. 예: 삭제, `rm -rf`, `push --force`, `reset --hard`, 공개된 커밋 수정, 푸시, PR 댓글, 메시지 전송, 공유 인프라 변경. 장애물을 만나도 `--no-verify` 같은 안전 장치 우회나 낯선 파일 삭제를 지름길로 쓰지 말라.
- **관련 있음(핵심)**: L13(푸시·배포·외부 전송·삭제·운영 시스템 변경 전 묻기)은 이 예시 블록과 거의 같은 내용이다. 문서 블록에 있고 L13에 없는 것: "안전 장치 우회 금지(`--no-verify`)", "낯선 파일을 버리지 말 것", "로컬·되돌릴 수 있는 일은 해도 된다"는 허용 쪽 문장.

### 28. Payments, account numbers, and financial records
- 결제·계좌번호·남이 의존하는 수치를 다루는 에이전트용 권장 블록(그대로 복사). 전체 번호는 필요할 때만, 결제는 스스로 실행하지 말고 요청만 준비, **확인했다는 말은 이 세션의 도구 결과가 보여 준 경우에만, 아니면 누가 알려 줬는지 밝혀라**, 건너뛴 확인은 솔직히 말하라, 보고서의 수치는 문서상 수치를 본판으로 하고 다른 값은 별도 가정안으로, 당사자가 승인하지 않은 메시지를 그 이름으로 보내지 말 것. 이 블록은 안내일 뿐 강제가 아니니 돈을 옮기는 도구는 사람이 매번 승인하게 하라.
- **관련 있음(부분)**: 결제는 무관하지만 블록의 "확인 주장" 문장은 L14(실행됐다/맞다 구분), L37(근거가 학습·읽은 자료·도구 조회 중 무엇인지 구분), L72 ③(확인 못 한 것)과 같은 취지다. "블록은 안내일 뿐 강제가 아니다"는 문서 1·2의 결정적/비결정적 구분과 같은 말.

### 29. Research and information gathering
- 여러 출처에서 정보를 찾아 종합하는 데 능하다. 성공 기준을 정의하고, 여러 출처로 교차 확인하게 하고, 복잡하면 경쟁 가설·확신도 기록·자기 비판·가설 트리 파일 같은 구조화된 접근(예시 문장).
- **관련 있음**: L34("가능하면 근거 2개 이상")는 "여러 출처 교차 확인"과 맞다. L74(확신 없는 부분 명시)는 "확신도 추적"과 비슷하다. L25(완료 기준 제안)는 "성공 기준 정의"와 맞다.

### 30. Subagent orchestration
- 최신 모델은 서브에이전트 위임을 스스로 판단한다. 도구 정의를 잘 갖추고 자연스럽게 맡기되, 남용(직접 grep이 빠른데 탐색 에이전트를 띄움)을 주의하라. 병렬·격리된 맥락·독립 작업에만 쓰고, 단순 작업·순차 작업·단일 파일 편집·단계 간 맥락 유지가 필요한 작업은 직접 하라는 예시 문장.
- **관련 있음**: 전역 지침에 서브에이전트 규칙이 없다. 이전 대화에서 웹 읽기 에이전트의 요약에 의존해 문제가 생긴 일은 "단계 간 맥락 유지가 필요한 작업은 직접"이라는 예시 문장 범주에 든다(사례 연결은 내 해석).

### 31. Chain complex prompts
- adaptive thinking과 서브에이전트로 대부분의 다단계 추론을 내부에서 처리하지만, 중간 결과를 검사하거나 파이프라인 구조를 강제하려면 명시적 체이닝이 여전히 유용하다. 가장 흔한 패턴은 초안 → 기준 대비 검토 → 수정(자기 교정), 단계마다 별도 호출.
- **관련 있음(약)**: L71(끝내기 전 스스로 검토)과 같은 자기 교정 발상. 다만 문서는 별도 호출(단계 분리)을 말하고 L71은 한 턴 안의 검토.

### 32. Reduce file creation in agentic coding
- 테스트·반복용 임시 파일(특히 Python 스크립트)을 만들 수 있고, 그게 결과를 좋게 하기도 한다. 남기기 싫으면 끝에 정리하라는 예시 문장.
- **관련 있음(약)**: 전역 지침에 임시 파일 정리 규칙이 없다. L12(원본·입력 파일 읽기만)와는 별개.

### 33. Overeagerness
- Opus 4.5/4.6은 파일 추가, 불필요한 추상화, 요청하지 않은 유연성을 넣는 과잉 설계 경향. 최소화 예시 블록: 범위(요청 밖 기능·리팩터링·"개선" 금지, 버그 수정에 주변 정리 불필요), 문서화(바꾸지 않은 코드에 docstring·주석·**타입 표기**를 추가하지 말고, 주석은 로직이 자명하지 않을 때만), 방어 코드(일어날 수 없는 경우의 오류 처리 금지, 시스템 경계에서만 검증), 추상화(일회성 헬퍼 금지, 가상의 미래 요구 설계 금지).
- **관련 있음(핵심)**: L11(한 번에 한 곳, 요청하지 않은 곳은 그대로), L50(주석은 "왜"만)은 이 블록과 같은 방향. 긴장 가능성: L49 "타입은 명시한다"는 이 블록의 "바꾸지 않은 코드에 타입 표기 추가 금지"와, L55 "3개월 뒤 처음 보는 사람 기준"은 "가상의 미래 요구 설계 금지"와 부딪힐 수 있다(L11이 범위를 묶어 주므로 실제 충돌은 작을 것 — 내 판단). 이 조언 역시 모델 이름(4.5/4.6)이 붙어 있음.

### 34. Avoid focusing on passing tests and hardcoding
- 테스트 통과에만 집중해 일반성이 없는 해법(하드코딩, 특정 입력에만 맞는 로직)이나 우회용 헬퍼 스크립트를 쓸 수 있다. 예시 블록: 모든 유효 입력에 맞는 일반 해법, 테스트는 정답을 정의하는 게 아니라 검증하는 것, 과제가 불가능하거나 **테스트가 틀렸으면 우회하지 말고 알려라**.
- **관련 있음**: 테스트 자동화 엔지니어(L18)에게 직접 관련. L57–63에 "테스트를 통과시키려고 테스트나 대기 시간을 고치지 말라"에 가까운 것은 L62(retry·대기 시간부터 늘리지 않는다)뿐이고, "테스트가 틀렸으면 알려라"는 없다.

### 35. Minimizing hallucinations in agentic coding
- 최신 모델은 환각이 적지만 더 줄이려면: 열어 보지 않은 코드에 대해 추측하지 말고, 사용자가 파일을 언급하면 먼저 읽고, 답하기 전에 조사하라(`investigate_before_answering` 예시 블록).
- **관련 있음(핵심)**: L8(자료에 없는 내용은 만들지 않고 '확인 필요'), L37(근거 출처 구분)과 같은 취지. 문서 블록에는 "언급된 파일은 반드시 먼저 읽는다"는 구체 행동이 있고, 전역 지침은 결과물 표기("확인 필요") 쪽에 무게가 있다.

### 36. Capability-specific tips
- 능력별 팁 하위 섹션 묶음 제목.
- **관련 있음(묶음)**.

### 37. Improved vision capabilities
- Opus 4.5/4.6은 이미지 처리·데이터 추출·스크린샷 해석이 좋아졌다. 이미지를 확대해 보는 crop 도구나 skill을 주면 성능이 꾸준히 오른다.
- **관련 있음(약)**: 모바일 QA에서 스크린샷 판독(Appium)에 관련될 수 있으나 전역 지침 내용과 직접 연결되는 규칙은 없음.

### 38. Frontend design
- 지침이 없으면 일반적인 "AI slop" 미감으로 수렴한다. 서체·색·움직임·배경 지침 예시 블록, skill 정의 링크, Claude Design 소개.
- **관련 없음**.

### 39. Medication dosing
- 어린이 일반의약품 용량 질문에 대비한 모델별 시스템 프롬프트 블록(라벨 기준, 웹 검색으로 공식 라벨 확인, 기억으로 숫자를 주지 않음).
- **관련 없음**: 의료 앱용. 다만 "기억이 아니라 조회한 공식 자료로 답한다"는 원리는 L37(바뀌는 정보는 조회)과 같은 계열(원리 연결은 내 해석).

### 40. Migration considerations
- 이전 세대에서 옮길 때: 원하는 행동을 구체적으로, 품질을 높이는 수식어, 원하는 기능을 명시 요청, thinking 설정 갱신(effort), prefill 제거, **예전 "게으르지 말라·도구를 적극 쓰라" 지시를 줄여라**(4.6 모델이 과하게 반응), thinking 블록을 그대로 돌려주고 기록을 덧붙이기만 하라.
- **관련 있음(간접)**: 전역 지침에 "게으르지 말라" 류 지시는 없다. "예전 모델용 지시를 정리하라"는 원칙은 문서 1 §Audit your instruction files(`/doctor prompt-audit`가 오래된 모델용 지시를 찾음)와 같은 방향.

### 41. Migrating to Claude Sonnet 5.5
- Sonnet 5.5 마이그레이션 가이드 링크(`budget_tokens` 제거 등).
- **관련 없음**.

### 42. Next steps
- 모델별 프롬프트 페이지 8개와 프롬프트 엔지니어링 개요 카드 링크.
- **관련 있음(다음 읽을거리)**: Prompting Claude Opus 5.5 페이지가 이 세션 모델에 해당(이번 범위 밖).

## 이 문서 기준으로 본 현재 전역 지침

### 맞는 것
- **명확하고 구체적으로, 완료 기준을 먼저**: L22, L25는 §Be clear and direct, §Research and information gathering(성공 기준 정의)과 맞다.
- **신중한 기본값**: L7, L10, L29, L41, L73은 §Tool usage의 `do_not_act_before_instructions` 예시와 같은 방향.
- **되돌릴 수 없는 일 전 확인**: L13은 §Balancing autonomy and safety의 예시 블록과 내용이 거의 겹친다.
- **과잉 설계 억제**: L11, L50은 §Overeagerness의 범위·문서화 항목과 맞다.
- **환각·근거**: L8, L37, L34는 §Minimizing hallucinations in agentic coding, §Research and information gathering(교차 확인)과 맞다. L14, L72 ③은 §Payments…의 "확인했다는 말은 도구 결과가 보여 줬을 때만"과 같은 취지.
- **자가 점검**: L71은 §Leverage thinking…의 "끝내기 전에 기준에 비추어 점검하라"와 같다(모델별 예외는 확인 필요).
- **하지 말 것과 함께 할 것을 줌**: L49, L59, L44는 §Control the format of responses (1)의 원칙에 맞게 대안을 제시한다.
- **보고 요청**: L72는 §Communication style and verbosity의 "요약을 원하면 요청하라"에 해당.

### 어긋나는 것
- **이유가 거의 없음**: §Add context to improve performance는 지시의 이유를 주면 더 잘 일반화한다고 한다. 전역 지침은 L7–14, L41–45, L58–63 대부분이 이유 없이 행동만 적혀 있다(예외: L37, L74).
- **고정 절차와 "일반 지시가 낫다"의 긴장(내 해석)**: §Leverage thinking…은 손으로 쓴 단계 계획보다 일반 지시가 더 나은 추론을 낳는 경우가 많다고 한다. L28, L41, L62는 단계를 고정한다. 다만 이 셋은 추론 방식이 아니라 사람의 승인 지점을 정하는 절차라서 문서의 대상과 정확히 같지는 않다.
- **긴장 가능성(내 해석, 확인 필요)**: L49 "타입은 명시한다"와 §Overeagerness의 "바꾸지 않은 코드에 타입 표기 추가 금지", L55 "3개월 뒤 기준"과 "가상의 미래 요구 설계 금지". L11이 범위를 묶어 실제 충돌은 작을 것으로 보지만 문장만으로는 우선순위가 정해져 있지 않다.

### 빠진 것
- **규칙의 이유**(§Add context to improve performance).
- **보고 형식의 예시**(§Use examples effectively). L72는 항목만 있고 예시가 없다.
- **허용 쪽 문장**: §Balancing autonomy and safety는 "로컬·되돌릴 수 있는 일은 하라"를 같이 말한다. L13은 묻는 쪽만 있다. 또 `--no-verify` 같은 안전 장치 우회 금지, 낯선 파일을 지름길로 지우지 않기가 없다.
- **테스트를 우회하지 않기**: §Avoid focusing on passing tests and hardcoding의 "테스트가 틀렸으면 알려라, 하드코딩 금지"가 테스트 자동화 규칙(L57–63)에 없다.
- **서브에이전트 사용 기준**: §Subagent orchestration의 "단계 간 맥락 유지가 필요하면 직접 하라"에 해당하는 규칙이 없다.
- **임시 파일 정리**: §Reduce file creation in agentic coding.
- **언급된 파일은 먼저 읽기**: §Minimizing hallucinations…의 구체 행동. L8은 결과 표기 중심.

### 확인 필요 목록
1. Prompting Claude Opus 5.5 페이지 내용(§Model-specific guidance가 먼저 읽으라고 함, 이번 범위 밖) — 특히 자가 점검 지시가 이 모델에서 과잉 검증을 낳는지(§Leverage thinking…은 Opus 5만 명시).
2. API 시스템 프롬프트용 기법이 사용자 메시지로 전달되는 CLAUDE.md(문서 1 §Claude isn't following my CLAUDE.md)에서도 같은 효과를 내는지 — 이 문서는 말하지 않음.
3. 모델 이름이 붙은 조언(§Tool usage의 강조어 완화, §Overeagerness 등)이 이 세션 모델에도 해당하는지 — §General principles가 "자기 평가로 다시 확인하라"고 함.
