# Claude Code 전역 지침 설치 스크립트 (Windows PowerShell 5.1+)
# 저장소의 CLAUDE.md, rules/·agents/ 아래 .md 파일, skills/ 아래 모든 파일을 ~/.claude/ 아래 같은 상대 경로로 복사한다.
# 기존 파일이 있고 내용이 다르면 타임스탬프를 붙여 백업한 뒤 덮어쓴다.
# 저장소에서 지운 rules·agents·skills 파일은 대상에서 지우지 않는다. 사용자가 ~/.claude/ 아래에 직접 만든 파일을 건드리지 않기 위해서다.

param(
    # 실제 ~/.claude를 건드리지 않고 다른 폴더에 설치해 보며 확인하려고 둔 인자
    [string]$TargetRoot = (Join-Path $HOME '.claude')
)

$ErrorActionPreference = 'Stop'

function Install-ConfigFile {
    param(
        [Parameter(Mandatory)] [string]$Source,
        [Parameter(Mandatory)] [string]$Target
    )
    $targetDir = Split-Path $Target -Parent
    if (-not (Test-Path $targetDir)) {
        New-Item -ItemType Directory -Path $targetDir | Out-Null
    }
    if (Test-Path $Target) {
        if ((Get-FileHash $Source).Hash -eq (Get-FileHash $Target).Hash) {
            Write-Output "이미 최신: $Target"
            return
        }
        # 백업 이름이 .md로 끝나지 않아야 rules 폴더에서 rule로 다시 로드되지 않는다
        $backup = "$Target.bak-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
        Copy-Item $Target $backup
        Write-Output "기존 파일 백업: $backup"
    }
    Copy-Item $Source $Target -Force
    Write-Output "설치: $Target"
}

$claudeMd = Join-Path $PSScriptRoot 'CLAUDE.md'
if (-not (Test-Path $claudeMd)) {
    throw "원본 파일이 없습니다: $claudeMd"
}
Install-ConfigFile -Source $claudeMd -Target (Join-Path $TargetRoot 'CLAUDE.md')

$rulesSource = Join-Path $PSScriptRoot 'rules'
if (-not (Test-Path $rulesSource)) {
    Write-Output "rules 폴더가 없어 rules 설치를 건너뜀: $rulesSource"
} else {
    $ruleFiles = @(Get-ChildItem -Path $rulesSource -Filter '*.md' -File -Recurse)
    $rulesRootFull = (Resolve-Path $rulesSource).Path
    foreach ($rule in $ruleFiles) {
        $relative = $rule.FullName.Substring($rulesRootFull.Length).TrimStart('\', '/')
        Install-ConfigFile -Source $rule.FullName -Target (Join-Path (Join-Path $TargetRoot 'rules') $relative)
    }
    Write-Output "rules 파일 $($ruleFiles.Count)개 처리"
}

$agentsSource = Join-Path $PSScriptRoot 'agents'
if (-not (Test-Path $agentsSource)) {
    Write-Output "agents 폴더가 없어 agents 설치를 건너뜀: $agentsSource"
} else {
    $agentFiles = @(Get-ChildItem -Path $agentsSource -Filter '*.md' -File -Recurse)
    $agentsRootFull = (Resolve-Path $agentsSource).Path
    foreach ($agent in $agentFiles) {
        $relative = $agent.FullName.Substring($agentsRootFull.Length).TrimStart('\', '/')
        Install-ConfigFile -Source $agent.FullName -Target (Join-Path (Join-Path $TargetRoot 'agents') $relative)
    }
    Write-Output "agents 파일 $($agentFiles.Count)개 처리"
}

$skillsSource = Join-Path $PSScriptRoot 'skills'
if (-not (Test-Path $skillsSource)) {
    Write-Output "skills 폴더가 없어 skills 설치를 건너뜀: $skillsSource"
} else {
    # 스킬은 SKILL.md 옆에 보조 파일(참고 문서, 스크립트)을 둘 수 있어 .md만 고르지 않는다
    $skillFiles = @(Get-ChildItem -Path $skillsSource -File -Recurse)
    $skillsRootFull = (Resolve-Path $skillsSource).Path
    foreach ($skillFile in $skillFiles) {
        $relative = $skillFile.FullName.Substring($skillsRootFull.Length).TrimStart('\', '/')
        Install-ConfigFile -Source $skillFile.FullName -Target (Join-Path (Join-Path $TargetRoot 'skills') $relative)
    }
    Write-Output "skills 파일 $($skillFiles.Count)개 처리"
}

Write-Output "새 Claude Code 세션부터 적용됩니다. 확인: 새 세션에서 /context all → Memory files"
