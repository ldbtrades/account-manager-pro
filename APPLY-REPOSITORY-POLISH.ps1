param(
    [switch]$SkipBranchProtection,
    [switch]$SkipReleaseAssetUpdate,
    [switch]$SkipRepositoryMetadata,
    [switch]$SkipIssueSetup
)

$ErrorActionPreference = 'Stop'
$Repo = 'ldbtrades/account-manager-pro'
$Description = 'Windows account and browser-profile management with session controls, network verification, launch orchestration, and workflow automation.'
$Topics = @('windows', 'windows-desktop', 'account-management', 'browser-profiles', 'browser-automation', 'winui', 'vpn', 'workflow-automation')
$PackRoot = Split-Path -Parent $MyInvocation.MyCommand.Path

function Invoke-Gh {
    param([Parameter(ValueFromRemainingArguments = $true)][string[]]$Arguments)
    & gh @Arguments
    if ($LASTEXITCODE -ne 0) { throw "GitHub CLI command failed: gh $($Arguments -join ' ')" }
}

$repoRoot = (& git rev-parse --show-toplevel 2>$null)
if ($LASTEXITCODE -ne 0 -or -not $repoRoot) { throw 'Run this script from inside a local clone of ldbtrades/account-manager-pro.' }
$repoRoot = (Resolve-Path $repoRoot).Path
$remote = (& git -C $repoRoot remote get-url origin).Trim()
if ($LASTEXITCODE -ne 0) { throw 'Could not read the origin remote.' }
if ($remote -notmatch '(github\.com[:/]ldbtrades/account-manager-pro)(\.git)?$') {
    throw "The origin remote does not point to $Repo. Found: $remote"
}
$branch = (& git -C $repoRoot branch --show-current).Trim()
if ($branch -ne 'main') { throw "Check out main before running this script. Current branch: $branch" }
$status = & git -C $repoRoot status --porcelain
if ($status) { throw 'Your working tree has uncommitted changes. Commit or stash them before applying this pack.' }

if (-not (Get-Command gh -ErrorAction SilentlyContinue)) { throw 'GitHub CLI (gh) is required. Install it from https://cli.github.com/.' }
Invoke-Gh auth status --hostname github.com
$isAdmin = (& gh api "repos/$Repo" --jq '.permissions.admin').Trim()
if ($LASTEXITCODE -ne 0 -or $isAdmin -ne 'true') { throw 'The authenticated GitHub account must have repository admin permission.' }

$files = @(
    @{ Source = 'README.md'; Destination = 'README.md' },
    @{ Source = 'INSTALLATION.md'; Destination = 'INSTALLATION.md' },
    @{ Source = 'SHA256SUMS.txt'; Destination = 'SHA256SUMS.txt' },
    @{ Source = 'assets/account-manager-pro.png'; Destination = 'assets/account-manager-pro.png' },
    @{ Source = '.github/workflows/release-validation.yml'; Destination = '.github/workflows/release-validation.yml' },
    @{ Source = '.github/ISSUE_TEMPLATE/bug_report.yml'; Destination = '.github/ISSUE_TEMPLATE/bug_report.yml' },
    @{ Source = '.github/ISSUE_TEMPLATE/feature_request.yml'; Destination = '.github/ISSUE_TEMPLATE/feature_request.yml' },
    @{ Source = '.github/ISSUE_TEMPLATE/config.yml'; Destination = '.github/ISSUE_TEMPLATE/config.yml' },
    @{ Source = 'screenshots/ADD-REAL-SCREENSHOTS.txt'; Destination = 'screenshots/ADD-REAL-SCREENSHOTS.txt' }
)
foreach ($file in $files) {
    $source = Join-Path $PackRoot $file.Source
    if (-not (Test-Path -LiteralPath $source -PathType Leaf)) { throw "Pack file is missing: $($file.Source)" }
    $destination = Join-Path $repoRoot $file.Destination
    $directory = Split-Path -Parent $destination
    New-Item -ItemType Directory -Force -Path $directory | Out-Null
    Copy-Item -LiteralPath $source -Destination $destination -Force
}

if (-not $SkipRepositoryMetadata) {
    $editArgs = @('repo', 'edit', $Repo, '--description', $Description)
    foreach ($topic in $Topics) { $editArgs += @('--add-topic', $topic) }
    $editArgs += '--enable-issues'
    Invoke-Gh @editArgs
}

if (-not $SkipIssueSetup) {
    try {
        Invoke-Gh api --method PUT "repos/$Repo/private-vulnerability-reporting"
        Write-Host 'Private vulnerability reporting enabled.' -ForegroundColor Green
    } catch {
        Write-Warning "Could not enable private vulnerability reporting automatically. Check Settings > Security > Private vulnerability reporting. $($_.Exception.Message)"
    }
}

# Keep the release assets in GitHub Releases; remove only their duplicate root copies.
$rootDuplicates = @(
    'Account Manager Pro 6.5.18 Setup.exe',
    'Account Manager Pro 6.5.18 Portable.zip',
    'AccountManagerPro-CodeSigning.cer'
)
foreach ($name in $rootDuplicates) {
    $path = Join-Path $repoRoot $name
    if (Test-Path -LiteralPath $path) {
        & git -C $repoRoot rm -- $name
        if ($LASTEXITCODE -ne 0) { throw "Could not stage removal of $name" }
    }
}

& git -C $repoRoot add -- README.md INSTALLATION.md SHA256SUMS.txt assets .github screenshots
if ($LASTEXITCODE -ne 0) { throw 'Could not stage the repository polish files.' }
& git -C $repoRoot commit -m 'chore: polish public distribution repository'
if ($LASTEXITCODE -ne 0) { throw 'Git commit failed. Review the working tree and resolve the issue before continuing.' }
& git -C $repoRoot push origin main
if ($LASTEXITCODE -ne 0) { throw 'Push to origin/main failed. The local commit is preserved; resolve the push issue before continuing.' }

if (-not $SkipReleaseAssetUpdate) {
    $assetDir = Join-Path $env:TEMP ('amp-release-update-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Force -Path $assetDir | Out-Null
    foreach ($name in @('README.md', 'INSTALLATION.md', 'SHA256SUMS.txt')) {
        Copy-Item -LiteralPath (Join-Path $repoRoot $name) -Destination (Join-Path $assetDir $name)
    }
    Invoke-Gh release upload v6.5.18 (Join-Path $assetDir 'README.md') (Join-Path $assetDir 'INSTALLATION.md') (Join-Path $assetDir 'SHA256SUMS.txt') --clobber --repo $Repo
    Remove-Item -LiteralPath $assetDir -Recurse -Force
    Invoke-Gh release edit v6.5.18 --prerelease --repo $Repo
}

if (-not $SkipBranchProtection) {
    $protection = @{
        required_status_checks = $null
        enforce_admins = $true
        required_pull_request_reviews = @{
            dismiss_stale_reviews = $true
            require_code_owner_reviews = $false
            required_approving_review_count = 0
            require_last_push_approval = $false
        }
        restrictions = $null
        required_linear_history = @{ enabled = $true }
        allow_force_pushes = $false
        allow_deletions = $false
        required_conversation_resolution = @{ enabled = $true }
    } | ConvertTo-Json -Depth 12 -Compress
    $protection | & gh api --method PUT "repos/$Repo/branches/main/protection" --input - | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Warning 'Branch protection was not applied. Review repository plan/permissions and configure main protection in Settings > Branches.'
    } else {
        Write-Host 'main branch protection enabled: PR required, linear history, no force-push/deletion; no required CI check until the workflow has a successful run.' -ForegroundColor Green
    }
}

Write-Host ''
Write-Host 'Repository polish applied.' -ForegroundColor Green
Write-Host 'Next: open Actions, run Repository and release validation manually with tag v6.5.18, then add genuine Windows screenshots.' -ForegroundColor Cyan
