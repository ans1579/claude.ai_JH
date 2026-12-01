# 회사 PC 설치 체크리스트

회사 PC에서 이 저장소를 받은 뒤 **위에서부터 순서대로** 한다. 각 단계의 확인 항목이 맞을 때만 다음 단계로 간다.

- 전제: 회사 PC에는 예전에 직접 만든 지침이 이미 있다(회사가 배포한 것이 아님, 2026-12-01 사용자 확인).
- 왜 이 순서인가: `install.ps1`은 기존 지침과 **병합하지 않고 교체**한다. 기존 `~/.claude/CLAUDE.md`는 `CLAUDE.md.bak-yyyyMMdd-HHmmss`로 백업되지만, Claude Code는 `.bak` 파일을 읽지 않으므로 설치하는 순간 기존 지침은 적용되지 않는다(`install.ps1` 22–33행).
- 기존 지침은 실제 업무에서 만든 규칙이라 v2에 없는 "실사용 근거"다. 비교 없이 덮어쓰지 않는다.

## 이번에 하지 않는 것

- `settings.json`(권한·hook) 변경. 강제 설정은 "지금은 넣지 않음" 결정 그대로다(`docs/전역지침_강제후보.md` §결정).
- 회사 PC의 기존 지침 원본을 이 저장소에 올리는 것. 일반화한 규칙만 옮긴다.

---

## 0. 저장소 받기

저장소가 이미 있는지 확인한다.

```powershell
Test-Path $HOME\claude-config
```

- `False`면 받는다.

```powershell
git clone https://github.com/ans1579/claude.ai_JH.git $HOME\claude-config
```

- `True`면 최신으로 맞춘다.

```powershell
git -C $HOME\claude-config pull
```

- [ ] `git -C $HOME\claude-config log --oneline -1`이 이 문서를 추가한 커밋이거나 그 이후다.

## 1. 지금 무엇이 로드되고 있는지 확인 (읽기만)

```powershell
Test-Path "$HOME\.claude\CLAUDE.md"
```

```powershell
Get-ChildItem "$HOME\.claude" -Recurse -Filter *.md -ErrorAction SilentlyContinue | Select-Object FullName, Length, LastWriteTime
```

```powershell
Test-Path "C:\Program Files\ClaudeCode\CLAUDE.md"
```

- [ ] 기존 지침의 위치를 안다. `~/.claude/CLAUDE.md`가 아니라 업무 프로젝트의 `./CLAUDE.md`에 있을 수도 있다. 그 경우 `install.ps1`이 덮어쓰지 않으므로 2단계는 비교용으로만 한다.
- [ ] `~/.claude/rules/`에 기존 rule이 있는지 안다. 이름이 `typescript.md`, `test-automation.md`와 같으면 그 파일도 교체된다.
- [ ] 관리 정책 경로가 `True`면 그 파일도 읽어 본다. 회사가 배포한 지침은 사용자가 뺄 수 없고 우리 지침과 함께 로드된다(`docs/공식문서_정독_1_memory.md` 87, 157행).

## 2. 기존 지침을 보존용으로 복사

`.bak`과 별개로, 찾기 쉬운 곳에 둔다. **`~/.claude` 안이나 이 저장소 안에 두지 않는다.** `~/.claude/rules/` 아래 `.md`는 rule로 로드되고, 저장소 안에 두면 실수로 커밋될 수 있다.

```powershell
New-Item -ItemType Directory -Force "$HOME\claude-기존지침-백업" | Out-Null
```

```powershell
Copy-Item "$HOME\.claude\CLAUDE.md" "$HOME\claude-기존지침-백업\CLAUDE.md"
```

`~/.claude/rules/`가 있었다면 함께 복사한다.

```powershell
Copy-Item "$HOME\.claude\rules" "$HOME\claude-기존지침-백업\rules" -Recurse
```

- [ ] `$HOME\claude-기존지침-백업\CLAUDE.md`가 있고 크기가 원본과 같다.

## 3. 기존 지침과 v2 비교 (Claude Code에 맡기되 수정은 하지 않게)

회사 PC의 Claude Code에서 `$HOME\claude-config` 폴더로 새 세션을 열고 아래를 그대로 보낸다.

```text
읽기만 해 줘. 파일은 바꾸지 마.
비교 대상:
- A: $HOME\claude-기존지침-백업\CLAUDE.md (회사 PC에서 예전에 만든 지침)
- B: 이 저장소의 CLAUDE.md와 rules/*.md (v2)

A의 규칙을 한 줄씩 아래 셋 중 하나로 나눠 표로 보여 줘. 각 행에 A의 행 번호와, 해당하면 B의 파일:행을 붙여 줘.
1. 이미 B에 있다 (표현만 다름 포함)
2. B에 없고 가져올 만하다 — 왜 가져올 만한지 한 줄
3. B와 충돌한다 — 어느 쪽이 무엇을 말하는지

추가로, A에 사내 정보(사내 시스템·서버 주소·프로젝트명·사람 이름)가 들어 있는 행을 따로 표시해 줘. 이 행들은 GitHub에 올리지 않을 거야.
A의 전체 행 수 = 1 + 2 + 3 + (규칙이 아닌 행: 제목·빈 줄) 이 맞는지 마지막에 확인해 줘.
```

- [ ] A의 모든 규칙 행이 셋 중 하나로 분류됐다(행 수 대조가 맞다).
- [ ] 2·3번 항목마다 가져올지/버릴지를 내가 정했다.

## 4. 가져올 항목을 저장소에 반영

1. 저장소의 `CLAUDE.md`(또는 TS·테스트 규칙이면 `rules/` 해당 파일)를 고친다. `~/.claude/CLAUDE.md`를 직접 고치지 않는다.
2. 한 번에 한 항목씩 고치고, 사내 정보는 일반화한다(예: 사내 서버 이름 → "운영 서버").
3. `docs/전역지침_v2_변경표.md`에 "## 회사 PC 기존 지침 반영" 섹션을 만들고 가져온 것·버린 것·충돌을 어떻게 정했는지 적는다.
4. 커밋 전에 올라갈 파일에 사내 정보·비밀값이 없는지 확인한다.

```powershell
git -C $HOME\claude-config diff --stat
```

```powershell
git -C $HOME\claude-config diff
```

- [ ] `CLAUDE.md`가 200행 이내다(현재 71행).
- [ ] diff에 사내 정보가 없다.
- [ ] 커밋했다. 푸시는 확인한 뒤 따로 한다.

## 5. 설치 (리허설 → 실제)

먼저 임시 폴더에 설치해 무엇이 복사되는지 본다. 실제 `~/.claude`는 건드리지 않는다.

```powershell
powershell -ExecutionPolicy Bypass -File $HOME\claude-config\install.ps1 -TargetRoot "$env:TEMP\claude-rehearsal"
```

- [ ] 출력에 `설치: ...CLAUDE.md`와 `rules 파일 2개 처리`가 있다(rules 파일 수는 그 시점 저장소 기준).

실제로 설치한다.

```powershell
powershell -ExecutionPolicy Bypass -File $HOME\claude-config\install.ps1
```

- [ ] 출력에 `기존 파일 백업: ...CLAUDE.md.bak-...`이 있다(기존 지침이 있었다면).

## 6. 로드 확인 (새 세션에서)

설치는 **새 Claude Code 세션부터** 적용된다.

- [ ] 새 세션에서 `/context all` 또는 `/memory` → `~/.claude/CLAUDE.md`가 목록에 있다.
- [ ] `/config`의 **Project instructions** 값이 `managed-only`가 아니다. `managed-only`면 우리 지침이 로드되지 않는다(`docs/공식문서_정독_1_memory.md` 174행).
- [ ] `.ts` 파일 하나를 읽게 한 뒤 `/context all` → `rules/typescript.md`가 로드된다(`paths: **/*.{ts,tsx,mts,cts}`).
- [ ] `*.spec.ts` 또는 `tests/` 아래 파일을 읽게 한 뒤 → `rules/test-automation.md`가 로드된다.
- [ ] 업무 프로젝트에 자체 `CLAUDE.md`가 있다면 그것도 함께 로드되는지 본다. 전역과 프로젝트 지침은 병합된다(`docs/공식문서_정독_1_memory.md` 119행).

## 7. 쓰면서 기록할 것

지침 효과는 아직 검증하지 않았다. 다음 개정의 근거는 실제 사용 기록이다.

- Claude가 묻지 않고 푸시·삭제하거나 원본 데이터를 바꾼 사례 → `docs/전역지침_강제후보.md` §위반 사례 기록 (날짜, 명령, 상황).
- 지침이 오히려 방해된 장면, 지침에 없어서 반복해서 말한 규칙 → 같은 형식으로 메모. 5~10건이 쌓이면 줄별 점검(2일과정 p161: "이 줄이 없으면 Claude가 실수하는가")을 한다.

## 되돌리기

설치 후 문제가 있으면 백업을 되돌린다. `<타임스탬프>`는 5단계 출력에 나온 값이다.

```powershell
Copy-Item "$HOME\.claude\CLAUDE.md.bak-<타임스탬프>" "$HOME\.claude\CLAUDE.md" -Force
```
