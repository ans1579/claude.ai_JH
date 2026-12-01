# 공식 문서 정독 1 — How Claude remembers your project (memory)

## 읽기 기록

| 항목 | 값 |
| - | - |
| URL | https://code.claude.com/docs/en/memory (본문은 `.md` 버전 https://code.claude.com/docs/en/memory.md 로 읽음) |
| 읽은 날짜 | 2026-11-30 |
| 읽은 방법 | 앱 내장 브라우저 `navigate` → `get_page_text(max_chars=60000)`. 출력이 커서 도구 결과 파일로 저장됨 → 텍스트만 뽑아 scratchpad에 저장 → Read 도구로 1–290행, 290–671행 두 번에 나눠 **전 행** 읽음. 보조 에이전트(web-fetch 등)는 쓰지 않음 |
| 전체 글자 수 | 55,328자 (`.md` 페이지 `document.body.innerText.length`, 668행) |
| 읽은 글자 수 | 55,327자 (`get_page_text` 결과에서 도구가 붙인 머리말 82자 `Title/URL/Source element/---`를 뺀 본문) |
| 차이 | 1자. `get_page_text`가 본문 끝 개행 1자를 자른 것으로 보임(끝 300자를 직접 확인했고 마지막 줄 `Subagent memory` 링크까지 있음). 잘림·요약 대체 없음 |
| 섹션 수 대조 | `.md`에서 코드 블록 밖 제목 42개(H1 1 + 나머지 41). HTML 페이지(https://code.claude.com/docs/en/memory)의 "On this page" 목차 링크 41개 = H1 제외 41개와 **일치**. HTML 본문 제목(h1–h4)도 42개로 일치 |
| 제외한 것 | 코드 블록 안의 `# Additional Instructions`, `# Individual Preferences`, `# API Development Rules`, `## Claude Code` 4개는 예시 파일 내용이라 섹션이 아님 |
| 페이지 머리말 | 맨 위 "Documentation Index" 안내(llms.txt 링크) 3줄은 모든 docs `.md`에 붙는 공통 안내로 보이며 섹션 아님 |

전역 지침 기준 파일: `C:\vibe\claude-config\CLAUDE.md` (74행 + 끝 개행, 2,514자, 5,386바이트, SHA256 `726409053EA34106943273AE76F913728799D5154E6B0B03224A367E1FB640BC`). 아래 "L12" 같은 표기는 이 파일의 행 번호다.

## 섹션 제목 전체 (원래 순서, 42개)

1. (H1) How Claude remembers your project
2. (H2) CLAUDE.md vs auto memory
3. (H2) CLAUDE.md files
4. (H3) When to add to CLAUDE.md
5. (H3) Choose where to put CLAUDE.md files
6. (H3) Set up a project CLAUDE.md
7. (H3) Write effective instructions
8. (H4) Audit your instruction files
9. (H3) Import additional files
10. (H3) How CLAUDE.md files load
11. (H4) Load from additional directories
12. (H3) Organize rules with `.claude/rules/`
13. (H4) Set up rules
14. (H4) Path-specific rules
15. (H4) Rule frontmatter reference
16. (H4) Share rules across projects with symlinks
17. (H4) User-level rules
18. (H3) Manage CLAUDE.md for large teams
19. (H4) Deploy organization-wide CLAUDE.md
20. (H4) Exclude specific CLAUDE.md files
21. (H2) AGENTS.md
22. (H3) When Claude Code reads AGENTS.md
23. (H3) Choose which instruction files load
24. (H3) When AGENTS.md support is unavailable
25. (H3) Where AGENTS.md differs from CLAUDE.md
26. (H3) Remove an earlier AGENTS.md workaround
27. (H3) Share one file with other coding tools
28. (H3) Migrate instructions from other tools
29. (H2) Auto memory
30. (H3) Enable or disable auto memory
31. (H3) Storage location
32. (H3) How it works
33. (H3) Audit and edit your memory
34. (H2) View and edit with `/memory`
35. (H2) Troubleshoot memory issues
36. (H3) Claude isn't following my CLAUDE.md
37. (H3) My AGENTS.md isn't loading
38. (H3) I don't know what auto memory saved
39. (H3) My CLAUDE.md is too large
40. (H3) Claude ignores the end of my subdirectory CLAUDE.md
41. (H3) Instructions seem lost after `/compact`
42. (H2) Related resources

## 섹션별 요약과 전역 지침 관련성

### 1. How Claude remembers your project
- 세션은 매번 빈 컨텍스트로 시작하고, 세션 사이에 지식을 잇는 수단은 두 가지다: 사람이 쓰는 CLAUDE.md(또는 AGENTS.md)와 Claude가 스스로 쓰는 auto memory.
- 페이지가 다루는 범위(작성·정리, AGENTS.md, `.claude/rules/`, auto memory, 문제 해결)를 안내한다.
- **관련 있음**: 전역 지침이 바로 이 "사람이 쓰는 지속 지침"이다. 지침 전체의 위치를 정하는 출발점.

### 2. CLAUDE.md vs auto memory
- 표로 비교: CLAUDE.md는 사람이 쓰는 지시·규칙, 매 세션 전체 로드. auto memory는 Claude가 쓰는 학습·패턴, `MEMORY.md` 앞 200행 또는 25KB까지만 로드.
- 둘 다 **강제 설정이 아니라 컨텍스트**다. Claude 판단과 무관하게 막아야 하는 행동은 PreToolUse hook을 쓰라고 한다.
- 지시가 구체적이고 짧을수록 더 일관되게 따른다.
- **관련 있음(핵심)**: L12(원본 읽기만), L13(되돌릴 수 없는 일 전에 묻기)처럼 예외 없는 규칙은 CLAUDE.md만으로는 보장되지 않는다는 근거. "hook·권한으로 강제할지" 결정의 1차 근거다.

### 3. CLAUDE.md files
- CLAUDE.md는 프로젝트·개인 작업 방식·조직 전체에 대한 지속 지시를 담는 마크다운이고, 세션 시작마다 읽힌다.
- **관련 있음**: 전역 지침의 정의 그 자체.

### 4. When to add to CLAUDE.md
- 추가할 때: 같은 실수를 두 번 할 때, 코드 리뷰에서 알았어야 할 것이 나올 때, 지난 세션과 같은 정정을 또 칠 때, 새 팀원에게도 필요한 맥락일 때.
- 매 세션 필요한 사실(빌드 명령, 관례, 구조, "항상 X" 규칙)만 둔다. 여러 단계 절차나 코드 일부에만 해당하는 내용은 skill 또는 경로 한정 rule로 옮기라고 한다.
- **관련 있음(핵심)**: L67("반복 규칙은 CLAUDE.md에 넣자고 제안")과 같은 방향. 반면 L41–45(고칠 때 절차), L62(flaky 절차)는 "여러 단계 절차"라서 skill 후보, L48–49·L57–63은 TS/테스트 코드에만 해당하므로 경로 한정 rule 후보.

### 5. Choose where to put CLAUDE.md files
- 위치 4종과 로드 순서(넓은 범위 → 좁은 범위): 관리 정책(Windows `C:\Program Files\ClaudeCode\CLAUDE.md`), 사용자 `~/.claude/CLAUDE.md`, 프로젝트 `./CLAUDE.md` 또는 `./.claude/CLAUDE.md`, 로컬 `./CLAUDE.local.md`(gitignore).
- 사용자 범위의 쓰임 예로 코드 스타일 선호, 개인 도구 단축키를 든다. 프로젝트 지시는 사용자 지시보다 컨텍스트에서 뒤에 온다.
- 작업 디렉터리 위쪽 파일은 시작 시, 하위 디렉터리 파일은 필요할 때 로드.
- **관련 있음**: 전역 지침은 `install.ps1`로 사용자 범위에 복사된다. 프로젝트 지침이 뒤에 붙으므로 프로젝트별 규칙을 전역에서 빼서 프로젝트 CLAUDE.md로 옮겨도 함께 로드된다는 근거.

### 6. Set up a project CLAUDE.md
- 프로젝트 CLAUDE.md는 팀 공유용(빌드·테스트 명령, 코딩 표준, 아키텍처 결정, 이름 규칙, 공통 워크플로). 개인 선호보다 프로젝트 표준에 집중.
- 로드 확인은 `/context all`의 **Memory files** 목록. `/init`으로 초안 생성, `CLAUDE_CODE_NEW_INIT=1`이면 CLAUDE.md·skill·hook까지 묻는 대화형 흐름.
- **관련 있음**: "Playwright·Appium·TypeScript 규칙을 프로젝트 템플릿으로 옮길지" 결정과 직접 관련. 또 전역 지침이 실제 로드됐는지 `/context all`로 확인하는 방법을 제공.

### 7. Write effective instructions
- CLAUDE.md는 강제 설정이 아니므로 검증 가능할 만큼 구체적으로 쓴다(예: "2칸 들여쓰기" vs "코드를 잘 정리").
- 크기: 파일당 200행 미만 목표. 길수록 컨텍스트를 먹고 준수율이 떨어진다. import는 정리에는 도움되지만 비용은 줄지 않는다.
- 구조: 마크다운 제목과 글머리표로 묶는다. 일관성: 서로 모순되면 Claude가 임의로 하나를 고를 수 있으니 주기적으로 점검.
- **관련 있음(핵심)**: 74행이라 크기는 충족. 제목+글머리표 구조도 충족. 다만 L3–4(역할 선언), L53–55(판단 기준), L74("확신 없으면 명시")는 검증하기 어려운 추상 문장이고, L10·L28의 "큰 작업/작은 수정" 경계도 정의가 없다. 모순 가능성은 맨 끝 "어긋나는 것"에 적음.

### 8. Audit your instruction files
- `/doctor prompt-audit`가 오래된 모델용 지시, 없는 파일·명령 참조, 파일 간 모순을 찾아 수정안 보고서를 낸다. 적용 전에는 파일을 바꾸지 않는다.
- 기본 대상: CLAUDE.md, CLAUDE.local.md, AGENTS.md와 `.claude/`, `~/.claude/` 아래 rules·skills·commands·subagents·output styles. 특정 경로만 지정 가능.
- 번들 `/claude-api` skill로 동작하며 v2.1.283 이상 필요.
- **관련 있음**: 전역 지침 재구성 전후로 모순 점검 도구로 쓸 수 있음. 현재 설치 버전은 이번 세션의 PowerShell에서 `claude` 명령이 PATH에 없어 **확인 필요**.

### 9. Import additional files
- `@경로`로 다른 파일을 불러온다. 상대 경로는 import한 파일 기준, 최대 4단계 재귀. 공백은 백슬래시로 이스케이프, 따옴표로 감싸면 import 안 됨. 코드 스팬·코드 블록 안은 무시.
- 커밋하지 않을 개인 프로젝트 지시는 `CLAUDE.local.md`. 워크트리 간 공유는 홈 디렉터리 파일을 import.
- 프로젝트 파일의 외부 import는 처음에 승인 대화상자가 뜬다. 사용자 범위 파일(`~/.claude/CLAUDE.md`, `~/.claude/rules/`)의 import는 대화상자 없이 로드(Cowork 데스크톱 세션은 예외로 작업 디렉터리 밖 import를 건너뜀).
- **관련 있음**: 지금은 `install.ps1`이 파일을 복사한다. `~/.claude/CLAUDE.md`에 `@C:/vibe/claude-config/CLAUDE.md` 한 줄만 두는 방식도 문서상 가능(사용자 범위라 승인 없이 로드). 단, 이 앱(Claude 데스크톱) 세션이 문서의 "Cowork 세션"에 해당하는지는 **확인 필요**.

### 10. How CLAUDE.md files load
- 작업 디렉터리와 그 위 모든 디렉터리의 CLAUDE.md·CLAUDE.local.md를 로드하고, 덮어쓰지 않고 **이어 붙인다**. 루트 쪽이 먼저, 작업 디렉터리 쪽이 나중. 같은 디렉터리에선 local이 뒤.
- 하위 디렉터리 파일은 Claude가 그 디렉터리의 파일을 읽거나 쓸 때 로드.
- 블록 단위 HTML 주석(`<!-- -->`)은 컨텍스트에 넣기 전에 제거되어 토큰을 쓰지 않는다(코드 블록 안은 유지, Read로 열면 보임).
- **관련 있음**: 전역+프로젝트 지침이 합쳐진다는 점(우선순위가 아니라 병합)은 재구성 설계에 중요. HTML 주석은 L50("주석은 '왜'만")과 별개로, 지침 각 규칙의 "왜"(강의·문서 근거)를 토큰 비용 없이 남기는 데 쓸 수 있음.

### 11. Load from additional directories
- `--add-dir`로 추가한 디렉터리의 CLAUDE.md는 기본적으로 로드되지 않는다. `CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD=1`이면 로드(단 `paths`가 있는 rule은 제외).
- **관련 없음(직접)**: 전역 지침 내용과는 무관. 여러 작업 폴더를 붙여 쓰는 경우의 동작 참고용.

### 12. Organize rules with `.claude/rules/`
- 큰 프로젝트는 `.claude/rules/`에 주제별 파일로 나눈다. 경로 한정이 가능해 필요할 때만 로드되어 잡음과 컨텍스트를 줄인다.
- 항상 컨텍스트에 있을 필요가 없는 작업별 지시는 rules가 아니라 skill로(호출하거나 관련 있다고 판단될 때만 로드).
- **관련 있음**: 전역 지침의 "코드"(L47–55)와 "테스트 자동화"(L57–63)를 분리할 때 rules와 skill 중 어느 쪽인지 고르는 기준.

### 13. Set up rules
- 한 파일 한 주제, 설명적인 파일명, 하위 폴더까지 재귀 탐색. `paths`가 없는 rule은 `.claude/CLAUDE.md`와 같은 우선순위로 시작 시 로드.
- `--setting-sources`에서 `project`를 빼면 프로젝트 rule은 건너뜀.
- **관련 있음(간접)**: 분리할 경우의 파일 구성 방식(예: `testing.md`, `code-style.md`).

### 14. Path-specific rules
- YAML frontmatter `paths`로 glob 지정. 해당 파일을 Read/Write/Edit(또는 읽기로 간주되는 `cat`/`head`)할 때 로드.
- 패턴 기준 디렉터리: 프로젝트 rule은 `.claude` 폴더가 있는 디렉터리, 사용자 rule은 세션의 기본 작업 디렉터리. 중괄호 확장은 rule 하나당 1,000개·4MiB 예산.
- **관련 있음(핵심)**: L48–49(TS 함수형·named export·`any` 금지)를 `~/.claude/rules/typescript.md` + `paths: "**/*.{ts,tsx}"`로 옮기면 TS 파일을 다룰 때만 로드된다. 단 rule은 파일을 열 때 로드되므로, 파일을 아직 열기 전(계획 단계)에는 컨텍스트에 없다는 한계가 있음(문서 서술에서 내가 추론한 것).

### 15. Rule frontmatter reference
- rule에서 읽는 필드는 `paths` 하나뿐이고 나머지는 오류 없이 무시. YAML 파싱 실패 시 `paths` 없는 rule처럼 항상 로드되며 `claude --debug`로 오류 확인.
- **관련 없음(직접)**: 분리 시 작성 형식 참고용.

### 16. Share rules across projects with symlinks
- `.claude/rules/`는 심볼릭 링크를 지원. 작업 디렉터리 밖을 가리키는 링크는 외부 import처럼 승인 후에만, 그것도 `paths` 없는 것만 로드. 승인 없이 쓰려면 `~/.claude/rules/`에 두라고 한다. 네트워크 경로 링크는 따라가지 않는다.
- **관련 있음(간접)**: 프로젝트 템플릿을 여러 저장소에 공유하는 방법 후보. Windows 심볼릭 링크 제약은 27번 섹션 참조.

### 17. User-level rules
- `~/.claude/rules/`는 이 기기의 모든 프로젝트에 적용. 사용자 rule이 프로젝트 rule보다 먼저 로드되고, 서로 덮어쓰지 않는다. 충돌하면 Claude가 어느 쪽이든 따를 수 있으니 일관되게 유지.
- **관련 있음(핵심)**: "전역에서 빼서 프로젝트 템플릿으로" 외의 제3안 — 전역에 두되 `~/.claude/rules/`로 주제별 분리. `claude-config` 저장소와 `install.ps1`이 rules 폴더까지 복사하도록 바꿔야 하는지는 이후 결정 사항.

### 18. Manage CLAUDE.md for large teams
- 조직 단위로 지시를 중앙 관리하고 어떤 CLAUDE.md를 로드할지 통제하는 방법의 도입부.
- **관련 없음**: 개인 전역 지침이며 조직 배포 대상이 아님.

### 19. Deploy organization-wide CLAUDE.md
- 관리 정책 위치에 CLAUDE.md를 두고 MDM·그룹 정책 등으로 배포, 또는 `managed-settings.json`의 `claudeMd` 키. 이 파일은 `claudeMdExcludes`로 뺄 수 없다.
- 표로 역할 구분: 도구·명령·경로 차단은 `permissions.deny`, 샌드박스는 `sandbox.enabled` 같은 **설정**으로, 코드 스타일·행동 지침은 CLAUDE.md로. 설정은 Claude 판단과 무관하게 클라이언트가 강제한다.
- **관련 있음(원칙 차원)**: 조직 배포 자체는 무관하지만 "기술적 강제는 설정, 행동 안내는 CLAUDE.md"라는 구분은 개인 지침에도 그대로 적용된다. L12·L13 중 일부(예: `git push` 차단)는 개인 `settings.json`의 `permissions` 규칙으로 옮길 후보.

### 20. Exclude specific CLAUDE.md files
- 모노레포에서 관련 없는 상위 CLAUDE.md를 `claudeMdExcludes`(절대 경로 glob)로 건너뛴다. 모든 설정 계층에서 지정 가능하고 배열은 합쳐진다.
- **관련 없음**: 현재 개인 전역 지침 운용과 무관.

### 21. AGENTS.md
- 다른 코딩 에이전트용 `AGENTS.md`를 Claude가 프로젝트 지시로 읽을 수 있다. 기본값: CLAUDE.md/CLAUDE.local.md가 없을 때만 AGENTS.md를 읽는다. v2.1.277 이상.
- **관련 없음**: 전역 지침은 CLAUDE.md만 쓰고 AGENTS.md를 쓰지 않음.

### 22. When Claude Code reads AGENTS.md
- AGENTS.md 대신 읽히게 만드는 파일(작업 디렉터리와 상위의 CLAUDE.md, `.claude/CLAUDE.md`, CLAUDE.local.md)과, 판단에 **포함되지 않고 함께 로드되는** 파일(`~/.claude/CLAUDE.md`, 관리 CLAUDE.md, `.claude/rules/`)을 구분한다.
- **관련 있음(간접)**: 사용자 전역 지침은 AGENTS.md 프로젝트에서도 함께 로드된다는 근거. AGENTS.md를 쓰는 저장소에서 작업해도 전역 지침은 유지됨.

### 23. Choose which instruction files load
- `/config`의 **Project instructions** 값 4가지(`claude-md-or-agents-md` 기본, `claude-md-and-agents-md`, `claude-md`, `managed-only`). `managed-only`면 사용자 CLAUDE.md도 제외된다. 설정 파일에서는 `pluginConfigs` 아래 지정.
- **관련 있음(간접)**: 이 값이 `managed-only`이면 전역 지침이 로드되지 않는다. 현재 값은 이번에 조회하지 않음 → **확인 필요**(이번 세션은 설정 변경 금지라 읽기만 가능).

### 24. When AGENTS.md support is unavailable
- v2.1.277 미만, 내장 플러그인 비활성화, 업그레이드 직후 첫 세션 등에서는 CLAUDE.md만 읽고 설정 항목도 안 보인다.
- **관련 없음**: AGENTS.md를 쓰지 않음.

### 25. Where AGENTS.md differs from CLAUDE.md
- 설정으로 읽은 AGENTS.md는 `InstructionsLoaded` hook이 발생하지 않고, `--add-dir` 디렉터리에서 로드되지 않으며, 외부 import 승인 방식이 다르다.
- **관련 없음**.

### 26. Remove an earlier AGENTS.md workaround
- 예전 우회책(CLAUDE.md의 `@AGENTS.md`, 말로 읽으라고 지시, 심볼릭 링크, SessionStart hook)을 각각 어떻게 정리할지 안내. 말로 "읽어라"라고만 쓴 경우 Claude가 실제로 열지 않으면 내용을 못 본다.
- **관련 있음(원칙 차원)**: "말로 쓴 지시는 Claude의 선택에 달려 있다"는 같은 원칙의 또 다른 예. 지침에 "X 파일을 참고하라"를 쓰는 대신 import를 써야 확실히 로드된다는 근거.

### 27. Share one file with other coding tools
- CLAUDE.md에 `@AGENTS.md` import를 두고 그 아래 Claude 전용 지시를 추가하는 방식, 또는 심볼릭 링크.
- 심볼릭 링크 제약: Edit/Write 도구는 링크를 통해 쓰지 않는다. **Windows**에서는 링크 생성에 관리자 권한이나 개발자 모드가 필요하고, Git이 링크를 일반 텍스트로 체크아웃할 수 있어 import를 권한다.
- **관련 있음(간접)**: 사용자는 Windows 환경. `claude-config` → `~/.claude/CLAUDE.md` 연결을 복사 대신 링크로 바꾸는 안을 검토한다면, 문서는 Windows에서 import 쪽을 권한다는 근거.

### 28. Migrate instructions from other tools
- `/init`이 Cursor·Copilot 규칙(설정 시 AGENTS.md·Devin·Windsurf·Cline 규칙까지)을 읽어 CLAUDE.md에 반영. `/import`는 다른 에이전트 설정을 한 번 복사해 온다.
- **관련 없음**: 다른 도구에서 옮길 지침이 없음.

### 29. Auto memory
- Claude가 스스로 메모를 남긴다. 종류 4가지(`user`, `feedback`, `project`, `reference`)를 frontmatter `type`으로 기록.
- 코드에서 알아낼 수 있는 것(구조, 경로, 디버깅 수정)과 **CLAUDE.md에 이미 있는 것은 저장하지 않는다**. 매 세션 저장하지는 않고 미래에 쓸모 있는지로 판단.
- **관련 있음**: 사용자 프로필(L17–19)은 auto memory의 `user` 유형과 겹칠 수 있다. CLAUDE.md에 있으면 auto memory는 중복 저장을 피한다고 하므로 충돌은 적다. 전역 지침에 auto memory 운용 규칙은 없음.

### 30. Enable or disable auto memory
- 로컬 세션에서는 기본 켜짐. `/memory`에서 토글(사용자 설정 `autoMemoryEnabled`에 저장), 프로젝트별로 끌 수 있고 `CLAUDE_CODE_DISABLE_AUTO_MEMORY=1`로도 끔.
- 백그라운드 세션이나 다른 Claude Code 세션이 띄운 세션에서는 끌 수만 있고 켤 수 없다.
- **관련 없음(직접)**: 지침 내용과는 무관. 운용 설정 정보.

### 31. Storage location
- 프로젝트마다 `~/.claude/projects/<project>/memory/`. git 저장소 기준이라 워크트리·하위 폴더가 공유하고, git 밖이면 프로젝트 루트 기준. `autoMemoryDirectory`로 위치 변경 가능.
- `MEMORY.md` 색인 + 메모 하나당 주제 파일. 기기 로컬이며 기기 간 공유되지 않는다. 세션 기록 정리 주기에서 메모 파일은 제외.
- **관련 있음(간접)**: 이 세션의 memory가 `C:\Users\Administrator\.claude\projects\C--vibe\memory\`에 있는 것과 일치. auto memory는 `claude-config` 저장소로 동기화되지 않는다는 점은 "전역 설정을 git으로 관리"하는 지금 방식의 범위 밖.

### 32. How it works
- `MEMORY.md`는 앞 200행 또는 25KB 중 먼저 닿는 곳까지만 세션 시작 시 로드. 한도 근처면 줄이라는 안내, 넘으면 쓰기는 되지만 색인을 다시 쓰라는 오류.
- 이 한도는 `MEMORY.md`에만 해당. 시작 시 로드되는 CLAUDE.md는 4MiB 이하면 **전체**가 들어가고, 넘으면 통째로 건너뜀. 주제 파일은 시작 시 로드하지 않고 필요할 때 읽는다.
- 메인 대화의 auto memory는 subagent에 로드되지 않는다(fork는 예외). 메모 쓰기 시 `modified` 타임스탬프 기록.
- **관련 있음**: 전역 지침(5,386바이트)은 시작 시 전부 로드된다는 근거. 또 "subagent에는 메인 auto memory가 안 간다"는 점은 예전에 보조 에이전트 요약에 의존했던 문제와 같은 계열(서브에이전트는 맥락이 다르다)이지만, 전역 CLAUDE.md가 subagent에 로드되는지는 이 페이지에 없음 → **확인 필요**(sub-agents 문서 "What loads at startup").

### 33. Audit and edit your memory
- auto memory 파일은 평범한 마크다운이라 언제든 고치거나 지울 수 있고 `/memory`로 연다.
- **관련 없음(직접)**.

### 34. View and edit with `/memory`
- `/memory`는 사용자·프로젝트 범위의 CLAUDE.md, CLAUDE.local.md 등 메모리 파일 목록을 보여 주고, auto memory 토글과 폴더 열기를 제공한다.
- "기억해 줘"라고 하면 auto memory에 저장되고, CLAUDE.md에 넣으려면 "CLAUDE.md에 추가해"라고 직접 말하거나 직접 편집한다.
- **관련 있음**: L67("CLAUDE.md에 넣자고 제안")은 이 구분과 맞다 — 사용자가 승인해야 CLAUDE.md로 가고, 그냥 "기억해"는 auto memory로 간다. 다만 이 사용자의 전역 지침은 `claude-config` 원본을 복사하는 구조라, Claude가 `~/.claude/CLAUDE.md`를 직접 고치면 원본과 갈라진다(문서 밖 사실, 사용자 환경 기준).

### 35. Troubleshoot memory issues
- CLAUDE.md와 auto memory의 흔한 문제와 디버깅 방법 소개.
- **관련 있음(도입부)**: 하위 섹션 참조.

### 36. Claude isn't following my CLAUDE.md
- CLAUDE.md는 시스템 프롬프트가 아니라 **시스템 프롬프트 다음의 사용자 메시지**로 전달되며 엄격한 준수 보장은 없다. 특히 모호하거나 충돌하는 지시에서.
- 점검: `/context all`로 로드 확인, 위치 확인, 더 구체적으로, 파일 간 충돌 찾기, Claude Code가 스스로 넣는 안내(커밋·PR 규칙 등)와 경쟁하는지 확인(`includeGitInstructions`, `attribution` 설정).
- 특정 시점에 반드시 실행돼야 하는 일(커밋 전, 파일 편집 후)은 hook으로. 시스템 프롬프트 수준이 필요하면 `--append-system-prompt`(스크립트·자동화용).
- **관련 있음(핵심)**: (1) L13·L12처럼 "반드시"인 규칙은 hook/권한이 맞는 수단. (2) L28의 "확인 → 커밋" 단계는 Claude Code 내장 git 지침이나 앱의 커밋 동작과 겹칠 수 있음 — 실제 충돌 여부는 **확인 필요**. (3) 이 앱은 출력 스타일·작업 목록 등 자체 지시를 넣는데, L72(보고 형식)와 경쟁하는지는 이 문서 범위 밖 → **확인 필요**.

### 37. My AGENTS.md isn't loading
- 원인은 보통 경로상의 CLAUDE.md. 확인 순서 3단계(CLAUDE.md 존재, 버전, `/config` 값)와 `/memory`로 확인하는 법.
- **관련 없음**.

### 38. I don't know what auto memory saved
- `/memory`에서 auto memory 폴더를 열어 확인.
- **관련 없음(직접)**.

### 39. My CLAUDE.md is too large
- 200행 초과 파일은 컨텍스트를 많이 쓰고 준수율이 떨어질 수 있다. 4MiB 초과는 건너뜀. 경로 한정 rule로 나누거나 매 세션 필요 없는 내용을 덜어낸다. import로 쪼개도 컨텍스트는 줄지 않는다.
- 권장 길이 초과 시 시작할 때와 `/status`에서 경고, 파일 하나하나는 괜찮아도 합계가 넘으면 경고. `/doctor`는 코드에서 알 수 있는 내용은 덜어내고 함정·이유·기본과 다른 관례는 남기라고 제안.
- **관련 있음**: 현재 74행이라 해당 없음. 단 재구성 시 전역 + 프로젝트 + rules의 **합계**가 경고 대상이 될 수 있다는 점, 그리고 "함정·이유·기본과 다른 관례를 남긴다"는 기준은 무엇을 남길지 고를 때 쓸 수 있음.

### 40. Claude ignores the end of my subdirectory CLAUDE.md
- 필요할 때 로드되는 파일(하위 디렉터리 CLAUDE.md와 그 import, 하위 `.claude/rules/`, 경로 한정 rule — `~/.claude/rules/` 포함)은 파일당 크기 한도를 넘으면 앞부분만 들어간다. 한도: 200K 창은 40,000자, 1M 창은 모델에 따라 200,000자 또는 150,000자. `wc -m`으로 확인. v2.1.309 이전에는 이 한도가 없었다.
- **관련 있음(간접)**: TS/테스트 규칙을 경로 한정 rule로 옮길 경우 파일당 40,000자 안쪽이면 안전(현재 전역 지침 전체가 2,514자).

### 41. Instructions seem lost after `/compact`
- 프로젝트 루트 CLAUDE.md는 압축 뒤 디스크에서 다시 읽어 넣는다. 하위 CLAUDE.md와 `paths` rule은 다시 필요할 때 로드. 사라졌다면 대화로만 준 지시이거나 아직 다시 로드되지 않은 것이므로 CLAUDE.md에 넣으라고 한다.
- **관련 있음**: L66(대화가 길면 `/compact` 제안)과 연결. 대화로만 준 규칙은 압축 뒤 사라질 수 있다는 점이 L67(반복 규칙은 CLAUDE.md로)의 근거가 된다. 다만 이 섹션은 "프로젝트 루트 CLAUDE.md"만 명시하고 사용자 `~/.claude/CLAUDE.md`가 압축 뒤 다시 들어가는지는 직접 말하지 않음 → **확인 필요**(context-window 문서 "What survives compaction").

### 42. Related resources
- 설정 디버깅, Skills, Settings, Subagent memory 문서 링크.
- **관련 있음(다음 읽을거리)**: Skills(절차 분리), Settings(권한 강제), hooks-guide(본문 링크)는 이후 결정에 필요하지만 이번 정독 범위 밖.

## 이 문서 기준으로 본 현재 전역 지침

### 맞는 것
- **크기**: 74행·2,514자로 "200행 미만" 목표 충족(§7, §39). 시작 시 전체 로드(§32, 4MiB 이하).
- **구조**: `##` 제목 아래 글머리표로 주제별 묶음(§7 Structure). 전 영역 L6–74.
- **반복 규칙을 CLAUDE.md로**: L67은 §4의 추가 기준("같은 정정을 또 칠 때")과 같은 방향이고, §34의 "CLAUDE.md에 넣으려면 직접 요청" 구분과도 맞다.
- **사용자 범위에 맞는 내용**: L17(한국어 응답), L7–14의 작업 원칙은 모든 프로젝트에 적용되는 개인 선호로 §5의 사용자 범위 용도에 맞다.
- **구체적인 지시**: L7("질문 3개 이내"), L9("n과 출처"), L13(대상 작업을 괄호로 열거), L59("고정 sleep 금지")는 §7의 "검증할 수 있을 만큼 구체적으로"에 맞다.
- **`/compact` 제안**: L66은 §41과 연결된다(단 사용자 CLAUDE.md 재주입 여부는 확인 필요).

### 어긋나는 것
- **예외 없는 규칙을 문장으로만 둠**: L12(원본 읽기만), L13(푸시·배포·외부 전송·삭제 전 묻기)는 "반드시"인데, 문서는 CLAUDE.md가 강제 설정이 아니며 보장되지 않는다고 하고(§2, §36), 반드시 막아야 할 것은 PreToolUse hook이나 `permissions.deny` 같은 설정을 쓰라고 한다(§2, §19, §36). → hook/권한 이전 후보.
- **일부 영역에만 해당하는 규칙이 전역에 있음**: L48–49(함수형·named export·`any` 금지, TS 전용), L57–63(테스트 자동화)은 TS/테스트 코드를 다룰 때만 필요하다. 문서는 이런 것을 경로 한정 rule이나 skill로 옮기라고 한다(§4, §12, §14). → 프로젝트 템플릿 또는 `~/.claude/rules/`(§17) 후보.
- **여러 단계 절차가 전역에 있음**: L41–45(고칠 때 절차), L62(flaky 판단 절차), L28(큰 작업 5단계)은 §4의 "multi-step procedure는 skill로"에 해당할 수 있다. 다만 L28은 모든 작업에 쓰는 기본 흐름이라 매 세션 필요한 "항상 X" 규칙으로 볼 여지도 있음 — 판단은 사용자.
- **검증하기 어려운 추상 문장**: L3–4(역할 선언), L53–55(판단 기준 3개), L74("확신 없으면 명시")는 §7의 예시처럼 "맞게 했는지 확인할 수 있는" 형태가 아니다. L10 "큰 작업"과 L28 "작은 수정"의 경계도 정의되지 않았다.
- **충돌 가능성(내 판단, 확인 필요)**: L28("한 문장으로 끝나는 작은 수정은 바로 한다")과 L41("버그는 바로 고치지 말고 원인 후보를 먼저")은 "한 줄짜리 버그 수정"에서 서로 다른 행동을 요구할 수 있다. §7·§36은 충돌 시 Claude가 임의로 하나를 고를 수 있다고 한다.

### 빠진 것
- **로드 확인 방법**: 전역 지침이 실제로 로드됐는지 확인하는 절차(`/context all`의 Memory files, §6·§36)가 `claude-config` 운용 과정에 없다. 지침 안에 넣을 내용인지, `install.ps1` 뒤 수동 확인 절차인지는 사용자 결정.
- **규칙의 "왜"를 남길 자리**: 각 규칙의 근거(강의·문서 섹션)를 토큰 비용 없이 남기는 HTML 주석(§10)을 쓰지 않는다. 3개월 뒤 기준(L55)에 비추면 유용할 수 있음.
- **정기 점검 수단**: 모순·낡은 지시를 찾는 `/doctor prompt-audit`(§8)을 쓰는 절차가 없다(버전 v2.1.283 이상 필요, 현재 버전 확인 필요).
- **auto memory와의 역할 분담**: 무엇을 CLAUDE.md에 두고 무엇을 auto memory에 맡길지 규칙이 없다(§2, §29). L67이 일부만 다룬다.
- **배포 방식 대안**: 복사(`install.ps1`) 외에 `~/.claude/CLAUDE.md`에서 `@`로 원본을 import하는 방식(§9)이 가능하다. 문서는 Windows에서는 심볼릭 링크보다 import를 권한다(§27). 이 앱 세션이 "Cowork 세션" 예외에 걸리는지는 확인 필요.

### 확인 필요 목록
1. 설치된 Claude Code 버전(`claude`가 이 PowerShell의 PATH에 없음) — `/doctor prompt-audit`(v2.1.283+) 사용 가능 여부.
2. 사용자 `~/.claude/CLAUDE.md`가 `/compact` 뒤 다시 주입되는지(§41은 프로젝트 루트만 명시).
3. 전역 CLAUDE.md가 subagent에 로드되는지(§32는 auto memory만 언급).
4. 이 데스크톱 앱 세션이 §9의 "Cowork 세션" 예외에 해당하는지.
5. **Project instructions** 설정 현재 값(`managed-only`면 전역 지침 미로드, §23).
6. L28 "커밋" 단계·L72 보고 형식이 Claude Code/앱 자체 지시와 충돌하는지(§36).
