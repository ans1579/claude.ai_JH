# claude-config

Claude Code 전역 지침(`~/.claude/CLAUDE.md`)을 Git으로 관리하는 저장소.
바이브코딩 강의(Claude Code로 시작하는 바이브코딩 입문) 내용과 개인 작업 설정을 합친 지침이다.

## 구성

| 파일 | 역할 |
|---|---|
| `CLAUDE.md` | 전역 지침 원본. 매 세션 로드된다. 수정은 항상 이 저장소에서 한다 |
| `rules/*.md` | 특정 파일을 다룰 때만 로드되는 전역 규칙(`paths:` frontmatter). `~/.claude/rules/`로 설치된다 |
| `agents/*.md` | 전역 서브에이전트 정의(로그 분석 `log-analyzer`, 코드 리뷰 `code-reviewer`). `~/.claude/agents/`로 설치된다 |
| `skills/<이름>/` | 전역 스킬(`test-automation-review`: code-reviewer가 미리 불러오는 검토 절차). 폴더째 `~/.claude/skills/`로 설치된다 |
| `docs/` | 지침의 근거 문서(공식 문서 정독 0~4, v2 변경표, 강제 후보). 설치되지 않는다 |
| `install.ps1` | `CLAUDE.md`, `rules/`, `agents/`, `skills/`를 `~/.claude/` 아래 같은 경로로 복사한다. 기존 파일이 다르면 백업한다. 저장소에서 지운 rule·agent·skill 파일은 대상에서 지우지 않는다 |

## 새 PC에 설치

```powershell
git clone https://github.com/ans1579/claude.ai_JH.git $HOME\claude-config
```

```powershell
powershell -ExecutionPolicy Bypass -File $HOME\claude-config\install.ps1
```

## 지침을 고칠 때

1. 저장소의 `CLAUDE.md`를 고친다 (`~/.claude/CLAUDE.md`를 직접 고치지 않는다)
2. `install.ps1`을 실행해 이 PC에 반영한다
3. 새 Claude Code 세션에서 의도대로 동작하는지 확인한다
4. 확인한 상태만 커밋하고 푸시한다

```powershell
git add CLAUDE.md rules agents skills
```

```powershell
git commit -m "지침: 바꾼 내용 한 줄"
```

```powershell
git push
```

## 다른 PC에서 최신으로 맞출 때

```powershell
git -C $HOME\claude-config pull
```

```powershell
powershell -ExecutionPolicy Bypass -File $HOME\claude-config\install.ps1
```

## 넣지 않는 것

- 특정 프로젝트에만 쓰는 규칙 → 그 프로젝트의 `CLAUDE.md`
- 비밀번호, 토큰, 사내 자료 등 민감한 내용 (이 저장소는 공개하지 않는 것을 전제로 하되, 공개되어도 문제없는 내용만 둔다)
