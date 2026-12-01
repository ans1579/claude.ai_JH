# 공식 문서 정독 2 — Best practices for Claude Code

## 읽기 기록

| 항목 | 값 |
| - | - |
| URL | https://code.claude.com/docs/en/best-practices (본문은 `.md` 버전 https://code.claude.com/docs/en/best-practices.md 로 읽음) |
| 읽은 날짜 | 2026-11-30 |
| 읽은 방법 | 앱 내장 브라우저 `navigate` → `get_page_text(max_chars=60000)` → 도구 결과 파일에서 본문을 scratchpad로 추출 → Read 도구로 1–300행, 301–637행 두 번에 나눠 **전 행** 읽음. 보조 에이전트 사용 안 함 |
| 전체 글자 수 | 52,345자 (`.md` 페이지 `document.body.innerText.length`, 634행) |
| 읽은 글자 수 | 52,344자 (`get_page_text` 결과에서 도구 머리말 90자를 뺀 본문) |
| 차이 | 1자. 문서 1과 같은 패턴(끝 개행 1자). 마지막 줄 "Set up Claude Code for your organization" 링크까지 확인. 잘림·요약 대체 없음 |
| 섹션 수 대조 | `.md` 코드 블록 밖 제목 28개(H1 1 + 27). HTML 페이지 목차(`#table-of-contents`) 링크 27개 = H1 제외 27개와 **일치**. HTML 본문 제목도 28개 |
| 제외한 것 | 코드 블록 안 예시 CLAUDE.md의 `# Commands`, `# Conventions`, `# Gotchas`는 섹션이 아님 |
| 참고 | 페이지가 이 세션 환경과 같은 모델명(Opus 5.5 등)과 기본값(auto mode, medium effort)을 적고 있어 최신판으로 보임 |

전역 지침 기준 파일: `C:\vibe\claude-config\CLAUDE.md` (74행, SHA256 `726409053EA34106943273AE76F913728799D5154E6B0B03224A367E1FB640BC`). "L12"는 이 파일의 행 번호.

## 섹션 제목 전체 (원래 순서, 28개)

1. (H1) Best practices for Claude Code
2. (H2) Deterministic and non-deterministic instructions
3. (H2) Tell Claude what it can't see
4. (H3) Write a specific prompt
5. (H3) Brainstorm with Claude first
6. (H3) Keep CLAUDE.md short
7. (H3) Scope rules to one part of the codebase
8. (H3) Put team procedures in skills
9. (H3) Connect the tools Claude needs
10. (H2) Give Claude a check to run
11. (H3) Review against your spec
12. (H3) Enforce the check with a Stop hook
13. (H2) Enforce the rules that can't have exceptions
14. (H3) Enforce steps with hooks
15. (H3) Limit access with permission rules and the sandbox
16. (H3) Choose who a rule applies to
17. (H2) Change a default
18. (H3) Change the permission mode
19. (H3) Change the model and effort
20. (H3) Know what subagents cost
21. (H3) Keep cost and context down
22. (H2) Steer the session
23. (H2) Let Claude run without you
24. (H3) Run Claude from a script
25. (H3) Start runs on a schedule or an event
26. (H3) Run sessions in parallel
27. (H2) What you can stop doing
28. (H2) Related resources

## 섹션별 요약과 전역 지침 관련성

### 1. Best practices for Claude Code
- 기본값만으로도 대부분 첫 프롬프트가 잘 동작한다(auto mode, 서브에이전트 위임, 자동 압축). 이 페이지는 코드만 봐서는 알 수 없는 지식·규칙·제약이 있을 때 할 일을 다룬다.
- 세션이 기대와 다르게 가는 원인을 넷으로 나눈다: 정보 부족 → "볼 수 없는 것 알려 주기", 끝났다고 했는데 아님 → "검사 수단 주기", 절대 일어나면 안 되는 일 → "예외 없는 규칙 강제", 비용 과다 → "기본값 바꾸기".
- **관련 있음(핵심)**: 이 4분류가 전역 지침 규칙을 어디에 둘지 판단하는 틀이 된다. 예: L14("실행됐다/맞다 구분")는 "검사 수단", L13은 "예외 없는 규칙".

### 2. Deterministic and non-deterministic instructions
- 비결정적 지시(프롬프트, CLAUDE.md, skill)는 모델이 읽고 판단하므로 따른다는 보장이 없다. 결정적 지시(hook, deny 규칙, 관리 설정)는 하네스가 항상 실행한다. 표로 "무엇을 할지/무엇에 닿을지/언제 끝났나/얼마나 쓸지/최종 결정권" 각각의 두 형태를 비교.
- 대부분은 Claude가 판단하게 두는 편이 낫다. 지침에는 거의 늘 예외가 있고, 코드를 눈앞에 둔 Claude가 미리 써 둔 규칙보다 잘 판단하는 경우가 많다고 한다.
- 강조를 계속 덧붙여도 놓친다면 hook으로 옮길 신호이고, 반대로 선호에 불과한 hook은 지우라고 한다.
- **관련 있음(핵심)**: L12·L13은 결정적 수단 후보. 반면 L11("한 번에 한 곳만"), L41("버그는 원인 후보부터") 같은 고정 절차는 문서의 "대부분은 Claude가 판단" 원칙과 긴장 관계가 있다(어긋남 아님, 판단은 사용자).

### 3. Tell Claude what it can't see
- 저장소를 읽어 찾을 수 없는 것, 혹은 매 세션 다시 찾느라 시간이 드는 것만 적는다. 판별 질문 두 개: 코드를 읽어 찾을 수 있나? 실제로 찾아보러 갈까? 둘 다 "예"면 빼라.
- 현재 모델은 파일 구조·관례·테스트 프레임워크를 사람보다 빨리 파악한다고 한다.
- **관련 있음**: L18–19(역할·스택)는 프로젝트 저장소에서 대부분 찾을 수 있는 정보일 수 있다. 다만 전역(모든 프로젝트) 범위에서는 "이 사용자가 어떤 분야 사람인가"는 저장소에 없는 정보라 남길 근거도 있다.

### 4. Write a specific prompt
- 파일 이름, 증상, "고쳐졌다"의 모습을 처음부터 말하면 정정 한 번을 아낀다. 두 방법 중 선호가 있으면 미리 말한다. 가진 자료는 설명 대신 넘긴다(`@파일`, 스크린샷, 명령 출력 파이프).
- `think step by step`, `be thorough`는 키워드가 아니라 일반 문장이고, 생각의 양은 effort 설정이 조절한다. 대신 `be ambitious`는 여전히 효과가 있다(Claude는 요청을 보수적으로 읽어 최소한만 만드는 경향).
- 탐색할 때는 모호한 프롬프트도 괜찮다.
- **관련 있음**: L22(목표·맥락·형식·규칙·완료 기준 확인), L25(완료 기준을 예/아니오 문장으로)는 이 섹션과 같은 방향. L11("요청하지 않은 곳은 그대로")은 Claude의 보수적 경향을 더 강화하는 쪽이므로, "넓게 해 달라"는 요청과 부딪힐 때의 처리가 없다(내 해석).

### 5. Brainstorm with Claude first
- 원하는 것이 아직 정해지지 않았으면 Claude에게 인터뷰를 시켜 스펙이 나올 때까지 객관식 질문을 받게 한다. `SPEC.md`가 생기면 새 세션에서 그것으로 구현을 시작한다(깨끗한 컨텍스트 + 글로 된 완료 정의).
- **관련 있음**: L7("질문은 3개 이내")은 일상 요청에는 맞지만, 사용자가 "인터뷰해 줘"라고 할 때 3개 제한이 걸릴 수 있다. 문서는 "답이 스펙이 될 때까지" 묻는 방식을 권한다. 충돌 여부는 사용자 의도에 따라 다름 → 확인 필요.

### 6. Keep CLAUDE.md short
- CLAUDE.md는 매 세션 로드되어 관련 없는 작업에서도 주의를 조금씩 차지한다. 그래서 코드로 알 수 없는 것만 둔다: 확인 명령(테스트·타입체크·린트, 단일 테스트 실행법), 오해를 부르는 코드 위치, 저장소에 없는 결정, 두 번 정정한 것.
- 명령만 적고, 강제가 필요하면 Stop hook으로. "끝내기 전에 항상 타입체크" 같은 문장은 대부분 통하지만 매번은 아니다. `/init`, `/doctor`, `/doctor prompt-audit`로 다듬고, 개인 선호는 `CLAUDE.local.md`로.
- IMPORTANT를 덧붙여도 무시된다면 파일이 길어 묻혔거나, 예외 없는 규칙이라 hook으로 가야 한다는 뜻.
- **관련 있음(핵심)**: 전역 지침의 "결과 보고"(L70–74), "사실·숫자·근거"(L33–38) 같은 행동 규칙은 이 섹션이 예로 든 "명령·함정·결정" 유형과 성격이 다르다. 사용자 범위 파일의 용도(문서 1 §5: 개인 선호)에는 맞지만, "모든 작업에서 주의를 차지한다"는 비용은 같다.

### 7. Scope rules to one part of the codebase
- 코드 일부에서만 의미 있는 규칙은 `.claude/rules/`에 `paths:`를 붙여 그곳을 작업할 때만 로드한다(예: `src/api/**/*.ts`).
- **관련 있음**: L48–49(TS 규칙), L57–63(테스트 규칙)의 이동 후보 근거(문서 1 §14와 같은 내용).

### 8. Put team procedures in skills
- 팀의 릴리스 방법·장애 대응 문서 같은 절차 지식은 skill(`.claude/skills/<name>/SKILL.md`)로. Claude는 이름과 설명만 매 세션 보고, 필요할 때 본문을 읽으므로 CLAUDE.md보다 컨텍스트가 가볍다.
- 부작용이 있는 워크플로는 `disable-model-invocation: true`로 사람만 실행하게 한다. skill에도 "Claude가 스스로 못 찾는 것만 적는다"는 규칙이 적용된다.
- **관련 있음**: L41–45(고칠 때 절차), L62(flaky 절차)는 skill로 옮길 수 있는 "절차" 유형.

### 9. Connect the tools Claude needs
- 이슈 트래커·에러 대시보드처럼 다른 시스템에 있는 정보는 CLI(예: `gh`)가 가장 쉽고, CLI가 없으면 MCP. 연결된 MCP 서버는 쓰지 않아도 도구 이름과 설명이 컨텍스트에 들어가므로 필요 없는 것은 꺼 둔다. 타입 언어는 코드 인텔리전스 플러그인.
- **관련 없음(직접)**: 전역 지침에 도구 연결 규칙은 없음. 다만 "연결된 도구도 컨텍스트를 차지한다"는 점은 종합 문서의 컨텍스트 엔지니어링 근거로 씀.

### 10. Give Claude a check to run
- 끝났는지 알려 줄 수단이 없으면 Claude는 "끝나 보인다"로 멈추고, 사람이 테스트 스위트 역할을 하게 된다. 통과/실패를 돌려주는 것(테스트, 빌드 종료 코드, 린터, 픽스처 비교 스크립트, 브라우저 스크린샷)을 주면 스스로 고리를 닫는다.
- 강도 단계: 프롬프트로 요청 → `/goal`(별도 모델이 매 턴 확인) → Stop hook(하네스 강제) → 코드를 쓰지 않은 리뷰어(`/code-review`). 어떤 방법이든 **증거**(실행한 명령과 출력)를 요구하라. `/verify`로 앱을 직접 실행해 확인.
- **관련 있음(핵심)**: L14("실행됐다/맞다 구분"), L42(고친 뒤 다시 실행), L71–72(스스로 검토, 확인한 것과 방법)와 같은 방향. 문서 기준으로는 이것들이 "비결정적" 단계이며, 더 강하게 하려면 Stop hook·`/goal`이 있다.

### 11. Review against your spec
- 일반적인 버그 찾기 대신 스펙 대비 리뷰를 시키려면 리뷰 프롬프트를 직접 쓴다. "스타일은 건너뛰라"를 빼지 말라: 문제를 찾으라고 하면 리뷰어는 늘 뭔가를 찾고, 다 고치면 불필요한 추상화와 일어날 수 없는 경우의 테스트가 쌓인다.
- **관련 있음**: L73(잠재적 문제·더 나은 방법을 2~3개 제안)은 개수를 제한해 과잉 지적을 막는 효과가 있어 문서 취지와 맞는 편. 승인 전 미적용도 같은 방향.

### 12. Enforce the check with a Stop hook
- `.claude/settings.json`의 Stop hook 예시(`tsc --noEmit` 실패 시 exit 2로 종료를 막고 오류를 stderr로 Claude에 돌려줌). 연속 8번 막으면 하네스가 다음 막기를 무시하고 턴을 끝낸다(`CLAUDE_CODE_STOP_HOOK_BLOCK_CAP`로 조정).
- **관련 있음(간접)**: 전역 규칙 중 "끝내기 전에 X"(L71 자체 검토)를 강제하려면 이 형태가 되지만, L71은 기계적으로 판정할 수 없는 검토라 Stop hook의 명령형 검사에는 맞지 않는다(내 해석).

### 13. Enforce the rules that can't have exceptions
- 매번 일어나야 하는 일은 hook·deny 규칙·관리 설정으로. CLAUDE.md는 지침이고, Claude는 지침이 이번에는 해당 없다고 판단할 수 있다. 예: `.env` 읽기 금지, 편집 후 포매터, migrations 폴더 금지 → "거의"로 부족하면 설정으로 옮긴다.
- **관련 있음(핵심)**: L12, L13의 이동 근거.

### 14. Enforce steps with hooks
- hook은 루프의 고정 지점(도구 호출 전후, 종료 시도, 세션 시작 등)에서 셸 명령·HTTP·MCP 도구·prompt/agent hook을 실행. prompt/agent hook은 다른 모델이 판단하므로 결정적이지 않다. 진짜 강제는 command/http/mcp_tool + 필요 시 `onFailure: "block"`.
- PostToolUse 포매터 예, PreToolUse로 migrations 편집 차단 예. 단 hook은 **예외가 0인 규칙**용이며, 문서가 직접 `Prefer named exports`는 예외가 많으니 CLAUDE.md에 남기라고 예로 든다.
- **관련 있음(핵심)**: L48("named export")은 문서가 명시적으로 "hook이 아니라 CLAUDE.md"라고 한 바로 그 예다. 즉 TS 규칙은 hook 대상이 아니라 지침(전역 또는 경로 한정 rule) 대상.

### 15. Limit access with permission rules and the sandbox
- 권한 규칙(allow/ask/deny)은 실행·읽기·가져오기를 결정하고, deny는 auto·bypassPermissions 포함 모든 모드에서 유지된다. 예시에 `"ask": ["Bash(git push *)"]`가 있다.
- 규칙은 의도가 아니라 도구 호출에 매칭: `Read` deny는 `cat .env`도 잡지만 파일을 여는 스크립트는 못 잡는다. WebFetch deny는 `curl`을 못 막는다(샌드박스 켜면 가능). OS 수준 제한은 sandbox(macOS·Linux·WSL2), strict 모드는 샌드박스 밖 재시도를 끔.
- auto mode는 분류 모델의 판단이라 틀릴 수 있으니 "절대" 규칙은 deny나 hook에.
- **관련 있음(핵심)**: L13의 "푸시"는 `ask: Bash(git push *)`로 그대로 옮길 수 있는 형태. L12(원본 데이터 읽기만)는 해당 경로에 `Edit`/`Write` deny로 표현할 수 있으나 "원본"이 어디인지 경로가 정해져야 함. 또 "규칙은 의도가 아니라 호출에 매칭"이라는 한계도 같이 기록. 샌드박스 지원 OS 목록에 네이티브 Windows가 없다(사용자는 Windows) — Windows 지원 여부는 이 문서만으로 **확인 필요**.

### 16. Choose who a rule applies to
- `~/.claude/settings.json`과 `.claude/settings.local.json`은 본인만, `.claude/settings.json`은 커밋하면 저장소 전원(allow는 신뢰 대화상자 수락 후), 관리 설정은 조직(개인 설정으로 덮을 수 없음).
- 강제 규칙 수는 작게 유지하라. hook·deny도 가끔 잘못 발동하고 유지 비용이 있다. 40개쯤 되면 대부분 Claude가 판단할 수 있었던 선호일 것.
- **관련 있음**: 전역 지침의 강제 버전은 `~/.claude/settings.json`에 둘 내용이며, `claude-config` 저장소가 settings까지 관리하는지는 이번에 확인하지 않음 → **확인 필요**. "강제 집합을 작게"는 L12·L13 중에서도 정말 예외 없는 것만 고르라는 근거.

### 17. Change a default
- 시간·토큰·중단이 과하지 않으면 기본값을 두라. 과하면 `/usage`로 원인을 본다. 기본값 네 가지: auto mode, Opus 5.5 medium effort, 필요 시 서브에이전트 위임, 자동 압축.
- **관련 없음(직접)**: 전역 지침에 모델·권한 기본값 관련 규칙은 없음.

### 18. Change the permission mode
- Manual은 안전하지만 승인 피로가 생기고, bypassPermissions는 일회용 컨테이너에서만. auto mode는 분류 모델이 `curl | bash`, 운영 배포·마이그레이션, 남의 작업 위 force push, 민감 데이터 외부 전송, Claude가 읽은 내용이 시킨 듯한 행동 등을 막는다. 연속 3번(총 20번) 막히면 다시 묻는 모드로.
- 대화로 "내가 리뷰하기 전엔 푸시하지 마"라고 하면 분류기가 막는 신호로 쓰지만 압축 때 사라질 수 있으니 중요한 것은 deny 규칙에. `autoMode`의 `"$defaults"` 유지, `autoMode`는 `~/.claude/settings.json`에만.
- **관련 있음**: L13이 열거한 항목(푸시·배포·외부 전송·운영 시스템 변경)은 auto mode 분류기가 기본으로 보는 항목과 상당 부분 겹친다. 다만 문서는 분류기가 판단이라 틀릴 수 있다고 하므로 "겹친다"가 "보장된다"는 뜻은 아님.

### 19. Change the model and effort
- effort가 생각의 양을 정하는 주 수단이며 예전의 프롬프트 문구를 대체한다. 기본 medium. high/xhigh는 놓치기 쉬운 경우(남의 코드 버그, **flaky 테스트**, 스키마 변경), low는 빠른 왕복, max는 사람 없이 풀 어려운 문제. 한 번만 필요하면 `ultrathink`.
- **관련 있음(간접)**: L62(flaky 분석 절차)는 문서가 effort를 올리라고 한 사례와 같은 상황. 지침 문장 대신 effort 조절도 수단이 된다는 점.

### 20. Know what subagents cost
- 서브에이전트가 유리한 경우: 독립 작업 병렬, 긴 출력을 메인 대화에서 분리, 작성 과정을 못 본 리뷰어, 도구를 줄인 작업. 비용은 주로 토큰, 때로는 시간(맥락을 다시 모아야 해서 더 느릴 수 있음). 같은(또는 작은) 모델이므로 **더 똑똑한 답이 나오지는 않는다**.
- 줄이는 법: 단순 작업은 `model: haiku`, 짧은 요약만 받기, `/usage` 확인, `tools: Read, Grep, Glob`로 편집 불가 리뷰어(하네스가 강제).
- **관련 있음**: 전역 지침에 서브에이전트 규칙은 없음. 이전 대화의 문제(웹 읽기 에이전트의 요약만 보고 "읽었다"고 함)는 "짧은 요약을 받는" 설계의 부작용이며, 문서는 요약을 받는 것을 비용 절감책으로 권한다 — 즉 정확성이 중요한 정독에는 맞지 않는다는 것은 문서에 없는 내 해석.

### 21. Keep cost and context down
- 대부분 1M 창과 자동 압축이라 컨텍스트가 바닥나는 일은 드물지만, 필요 없는 컨텍스트에도 매 요청 비용을 낸다(캐시가 따뜻하면 할인).
- `/usage` 먼저. `/clear`는 무관한 작업 사이에(비용 0, 이름 붙이기 가능), `/compact`는 초점을 주어서(긴 세션에서는 그 자체가 큰 요청). 백그라운드 작업(`/loop`, goal 검사, 서브에이전트)도 계속 요청을 보낸다. 캐시 수명: 구독 약 1시간, API 키 등 5분.
- **관련 있음**: L66("주제가 바뀌면 /clear, 길어지면 /compact 제안")과 같은 방향. 문서는 `/compact`를 쓸 때 초점을 주라고 하고 비용이 크다고 하므로 L66의 "/compact 제안"에 그 조건이 없다.

### 22. Steer the session
- 첫 1분을 지켜보고, 엇나가면 바로 `Esc`, 두 번 정정해도 안 되면 세 번째 정정 대신 `/clear` 후 배운 것을 담은 새 프롬프트. `/rewind`로 코드·대화 되돌리기(단 Bash로만 바꾼 파일은 복원 안 됨), `/btw`는 기록에 남지 않는 질문, `/rename`과 `--resume`.
- **관련 있음(핵심)**: L43("같은 문제를 두 번 고쳐도 안 되면 멈추고 정리해 알린다")과 거의 같은 기준(두 번). 문서는 그 다음 행동으로 `/clear` + 새 프롬프트를 권하는데, L43은 "알린다"에서 끝난다.

### 23. Let Claude run without you
- 무인 실행 전 다섯 질문: 완료 모습을 아는가, 스스로 확인할 수 있나, 무엇을 건드려도 되나, 무엇이 멈추게 하나(`--max-turns`, `--max-budget-usd`), 결과는 어디로 가고 누가 승인하나. 사람에게 남는 것은 시작, 이번 "완료"의 정의, 마지막 승인.
- **관련 있음**: L3–4(판단·책임은 사용자)와 L13(되돌릴 수 없는 일 전 확인)의 취지와 같다. 다만 문서는 이를 "무인 실행" 맥락의 체크리스트로 제시하며, 전역 지침에는 무인 실행에 대한 구분이 없다.

### 24. Run Claude from a script
- `claude -p`로 CI·git hook·셸 루프에서 실행. `--bare`는 hook·skill·플러그인·MCP·**CLAUDE.md**를 건너뛴다. `--append-system-prompt`, `--settings`, `--allowedTools`, `--permission-mode dontAsk`, `--output-format json`. 세 파일로 먼저 시험하라.
- **관련 있음(간접)**: `--bare`로 돌리면 전역 지침이 적용되지 않는다는 사실. 사용자가 QA 자동화에 `claude -p`를 쓸 경우 전역 지침에 기대면 안 된다는 근거.

### 25. Start runs on a schedule or an event
- 세션 안에서는 `/loop`, 노트북이 닫혀 있어도 돌리려면 `/schedule`(클라우드 예약 작업, claude.ai 로그인 필요). 무인 클라우드 작업 전에는 `main`을 우회할 수 없는 브랜치 규칙으로 보호하고 처음 몇 번은 지켜보라.
- **관련 없음(직접)**: 전역 지침 범위 밖.

### 26. Run sessions in parallel
- 별도 작업은 각자 worktree에서(`claude -w`, 데스크톱 앱, 클라우드). `.worktreeinclude`로 gitignore된 작은 파일 복사, 큰 폴더는 `worktree.symlinkDirectories`. `/batch`는 큰 기계적 변경을 5–30 단위로 나눠 PR. 두 번째 세션은 가장 쉬운 독립 리뷰어.
- **관련 없음(직접)**: 전역 지침에 병렬 세션 규칙은 없음.

### 27. What you can stop doing
- 모델이 따라잡아 필요 없어진 예전 조언 표: (1) 컨텍스트 창을 공격적으로 관리 → 1M·자동 압축이라 드묾, 단 작업 사이 `/clear`는 여전히 가치. (2) IMPORTANT·대문자 강조 → 과잉 적용을 부름, 꺾이면 안 되는 규칙은 hook/deny로, 묻히면 파일을 줄여라. (3) 컨텍스트 보호용 서브에이전트 → 드문 문제. (4) 더 좋은 답을 위한 위임 → 나아지지 않음(새 리뷰어는 다름). (5) `think hard` 등 → effort로. (6) "계속해, 게으르지 마" → 과잉 작업 유발, 대신 검사 수단. (7) 아키텍처·파일 구조를 CLAUDE.md에 → Claude가 직접 읽음.
- **관련 있음(핵심)**: L68("큰 파일은 통째로 읽지 말고 필요한 부분만")은 (1)번 "공격적 컨텍스트 관리" 유형에 가깝다. 다만 문서도 "집중된 컨텍스트가 더 좋은 답과 낮은 비용"이라고 하므로 완전히 낡은 조언이라고 단정할 수는 없음. L13의 "반드시"는 (2)번의 강조 유형이지만 한 단어 수준.

### 28. Related resources
- How Claude Code works, context window, Extend Claude Code, 권한 모드·권한 설정, 비용, headless, routines, 조직 설정 링크.
- **관련 있음(다음 읽을거리)**: context-window 문서는 문서 1의 "확인 필요"(압축 뒤 사용자 CLAUDE.md 재주입)를 풀 수 있는 곳. 이번 범위 밖.

## 이 문서 기준으로 본 현재 전역 지침

### 맞는 것
- **완료 기준을 먼저**: L22, L25는 §Write a specific prompt("고쳐졌다의 모습을 처음부터")와 같은 방향.
- **증거로 보고**: L14, L42, L71–72는 §Give Claude a check to run의 "증거를 요구하라"와 맞다.
- **두 번 실패하면 멈춤**: L43은 §Steer the session의 "두 번 정정 후 `/clear`"와 같은 기준.
- **작업 사이 `/clear`**: L66은 §Keep cost and context down과 §What you can stop doing (1)의 "그래도 `/clear`는 가치 있음"과 맞다.
- **반복 정정은 CLAUDE.md로**: L67은 §Keep CLAUDE.md short의 "두 번 정정한 것"과 맞다.
- **제안 개수 제한·승인 전 미적용**: L73은 §Review against your spec의 과잉 지적 경고와 같은 방향.
- **사람이 최종 결정**: L3–4, L13은 §Let Claude run without you의 "시작·완료 정의·승인은 사람"과 맞다.
- **named export를 지침으로 둠**: L48은 §Enforce steps with hooks가 "CLAUDE.md에 남길 예"로 든 바로 그 규칙이다(hook으로 옮기지 말라는 근거).

### 어긋나는 것
- **예외 없는 규칙이 문장으로만 있음**: L12, L13. §Deterministic and non-deterministic instructions, §Enforce the rules that can't have exceptions, §Limit access with permission rules and the sandbox가 hook/deny/ask로 옮기라고 한다. 특히 "푸시"는 문서 예시 `ask: Bash(git push *)`와 같은 형태.
- **모든 작업에 로드되는 부분 규칙**: L48–49, L57–63은 §Keep CLAUDE.md short("모든 줄이 모든 작업에서 주의를 차지")와 §Scope rules to one part of the codebase 기준으로 경로 한정 rule 후보.
- **절차가 CLAUDE.md에 있음**: L41–45, L62는 §Put team procedures in skills 기준으로 skill 후보.
- **고정 절차와 "Claude가 판단" 원칙 사이의 긴장(내 해석)**: §Deterministic and non-deterministic instructions는 "대부분은 Claude가 판단하는 편이 낫다"고 한다. L11(한 번에 한 곳만), L41(항상 원인 후보부터)은 상황과 무관하게 같은 절차를 요구한다. 사용자가 의도한 통제이므로 "틀렸다"가 아니라 "문서의 기본 철학과 다른 선택"으로 기록.
- **`/compact` 제안에 조건이 없음**: L66. §Keep cost and context down은 초점을 주라고 하고 긴 세션에서는 그 자체가 큰 요청이라고 한다.
- **낡은 조언에 가까운 것**: L68은 §What you can stop doing (1)의 "공격적 컨텍스트 관리"에 가깝다(단정은 못 함).

### 빠진 것
- **확인 명령**: §Keep CLAUDE.md short와 §Give Claude a check to run은 "가장 유용한 한 줄은 검사 명령"이라고 한다. 전역 지침에는 검사 명령이 없다(전역이라 프로젝트별 명령이 없는 것은 자연스러움 — 프로젝트 템플릿에 들어갈 항목).
- **두 번 실패 후 다음 행동**: L43은 멈추고 알리는 데서 끝나고, 문서의 "`/clear` + 배운 것을 담은 새 프롬프트" 제안이 없다.
- **서브에이전트 사용 기준**: §Know what subagents cost의 "더 나은 답을 주지 않는다", "요약만 받는다"는 점에 대한 규칙이 없다. 이전 대화의 문제와 직결.
- **무인 실행 체크리스트**: §Let Claude run without you의 다섯 질문, §Run Claude from a script의 `--bare`가 CLAUDE.md를 건너뛴다는 점.
- **넓게 해 달라는 요청의 처리**: §Write a specific prompt의 `be ambitious`(Claude는 보수적으로 읽는다)에 대응하는 규칙이 없고, L11은 오히려 범위를 좁히는 쪽만 있다.

### 확인 필요 목록
1. 네이티브 Windows에서 sandbox를 쓸 수 있는지(§Limit access…는 macOS·Linux·WSL2만 열거).
2. `claude-config` 저장소가 `settings.json`(권한·hook)까지 관리하는지, `install.ps1`이 무엇을 복사하는지(이번에 읽지 않음).
3. L7의 "질문 3개 이내"를 인터뷰 요청(§Brainstorm with Claude first)에도 적용하려는 의도인지(사용자 판단).
