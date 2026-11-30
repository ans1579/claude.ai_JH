# Claude Code 전역 지침 설치 스크립트 (Windows PowerShell 5.1+)
# 저장소의 CLAUDE.md를 ~/.claude/CLAUDE.md로 복사한다.
# 기존 파일이 있고 내용이 다르면 타임스탬프를 붙여 백업한 뒤 덮어쓴다.

$ErrorActionPreference = 'Stop'

$source = Join-Path $PSScriptRoot 'CLAUDE.md'
$targetDir = Join-Path $HOME '.claude'
$target = Join-Path $targetDir 'CLAUDE.md'

if (-not (Test-Path $source)) {
    throw "원본 파일이 없습니다: $source"
}

if (-not (Test-Path $targetDir)) {
    New-Item -ItemType Directory -Path $targetDir | Out-Null
}

if (Test-Path $target) {
    $same = (Get-FileHash $source).Hash -eq (Get-FileHash $target).Hash
    if ($same) {
        Write-Output "이미 최신입니다: $target"
        exit 0
    }
    $backup = "$target.bak-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
    Copy-Item $target $backup
    Write-Output "기존 파일 백업: $backup"
}

Copy-Item $source $target -Force
Write-Output "설치 완료: $target"
Write-Output "새 Claude Code 세션부터 적용됩니다."
