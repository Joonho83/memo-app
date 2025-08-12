# GitHub 워크플로우 스크립트

# 입력값 설정
$ISSUE_TITLE = "Supabase 데이터베이스 통합 및 메모 상세보기 기능 추가"
$ISSUE_BODY = Get-Content -Path "issue_body.txt" -Raw
$PR_TITLE = "Supabase 데이터베이스 통합 및 메모 상세보기 기능 추가하라"
$PR_BASE = "stage"
$BRANCH_TYPE = "feature"

# 안전 가드
$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

Write-Host "🚀 GitHub 워크플로우 시작..." -ForegroundColor Green

# 1) 이슈 생성 및 번호 추출
Write-Host "📝 이슈 생성 중..." -ForegroundColor Yellow
$ISSUE_URL = gh issue create --title "$ISSUE_TITLE" --body "$ISSUE_BODY"
$ISSUE_NUMBER = [regex]::Match($ISSUE_URL, '\d+$').Value
if (-not $ISSUE_NUMBER) { 
    throw "이슈 번호를 추출하지 못했습니다. 응답: $ISSUE_URL" 
}
Write-Host "✅ 이슈 #$ISSUE_NUMBER 생성 완료" -ForegroundColor Green

# 2) 브랜치 생성/전환 + 형식 검증
$TARGET_BRANCH = "$BRANCH_TYPE/$ISSUE_NUMBER"
if ($TARGET_BRANCH -notmatch '^(feature|fix|hotfix)/\d+$') {
    throw "브랜치 규칙 불일치: $TARGET_BRANCH"
}

Write-Host "🌿 브랜치 전환/생성 중: $TARGET_BRANCH" -ForegroundColor Yellow
# 로컬에 브랜치 존재 여부 확인 후 전환/생성
git rev-parse --verify --quiet "refs/heads/$TARGET_BRANCH" *> $null
if ($LASTEXITCODE -eq 0) {
    git switch "$TARGET_BRANCH" | Out-Null
    Write-Host "✅ 기존 브랜치로 전환: $TARGET_BRANCH" -ForegroundColor Green
} else {
    git switch -c "$TARGET_BRANCH" | Out-Null
    Write-Host "✅ 새 브랜치 생성: $TARGET_BRANCH" -ForegroundColor Green
}

# 3) 변경사항 확인 → 있으면 커밋
Write-Host "📦 변경사항 확인 중..." -ForegroundColor Yellow
$changes = git status --porcelain
if ($changes) {
    git add -A | Out-Null
    git commit -m "$PR_TITLE" | Out-Null
    Write-Host "✅ 커밋 완료: $PR_TITLE" -ForegroundColor Green
} else {
    Write-Host "ℹ️ 커밋할 변경사항 없음" -ForegroundColor Blue
}

# 4) 브랜치 푸시
$currentBranch = (git rev-parse --abbrev-ref HEAD).Trim()
if ($currentBranch -ne $TARGET_BRANCH) {
    throw "현재 브랜치가 이슈 브랜치가 아닙니다: $currentBranch"
}

Write-Host "🚀 브랜치 푸시 중..." -ForegroundColor Yellow
# 원격 브랜치 존재 여부 확인 후 최초엔 -u, 이후 일반 push
$remoteExists = git ls-remote --heads origin "$TARGET_BRANCH"
if ($remoteExists) {
    git push | Out-Null
    Write-Host "✅ 브랜치 푸시 완료" -ForegroundColor Green
} else {
    git push -u origin "$TARGET_BRANCH" | Out-Null
    Write-Host "✅ 브랜치 최초 푸시 완료" -ForegroundColor Green
}

# 5) PR 생성
$PR_BODY = @"
## 개요🔎

Resolved #$ISSUE_NUMBER

Supabase 데이터베이스 통합 및 메모 상세보기 기능 추가

## 작업사항✍🏻

- Supabase 클라이언트 설정 및 데이터베이스 타입 정의 추가
- MemoService 클래스를 통한 완전한 CRUD 연동 구현
- 마크다운 렌더링과 문법 하이라이팅이 포함된 MemoDetailModal 컴포넌트 추가
- useMemos 훅을 MemoService 연동으로 리팩토링
- 필요한 의존성 패키지 추가 (Supabase, react-markdown, react-syntax-highlighter 등)

## 주의사항❗️

- 데이터베이스 연결 설정 확인 필요
- 마크다운 렌더링 성능 최적화 적용
- 반응형 디자인과 접근성 고려한 UI/UX 구현
"@

Write-Host "📋 PR 생성 중..." -ForegroundColor Yellow
$PR_URL = gh pr create --base "$PR_BASE" --title "$PR_TITLE" --body "$PR_BODY"
Write-Host "✅ PR 생성 완료: $PR_URL" -ForegroundColor Green

Write-Host "🎉 GitHub 워크플로우 완료!" -ForegroundColor Green
Write-Host "📌 이슈: $ISSUE_URL" -ForegroundColor Cyan
Write-Host "📌 PR: $PR_URL" -ForegroundColor Cyan 