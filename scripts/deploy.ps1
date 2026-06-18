# F: 드라이브 도구만 사용해 Git 저장소 초기화 → GitHub push → Pages 활성화
# 사용: PowerShell에서  F:\3D MIND\scripts\deploy.ps1
param(
    [string]$RepoUrl = "",
    [string]$RepoName = "continuous-space-minesweeper",
    [switch]$UseExisting,
    [switch]$SkipPages
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\env.ps1"

function Ensure-Directory([string]$Path) {
    if (-not (Test-Path $Path)) {
        New-Item -ItemType Directory -Force -Path $Path | Out-Null
    }
}

function Ensure-GitHubCliOnF {
    if (Test-Path $script:GhExe) {
        Write-Host "[OK] GitHub CLI 이미 있음: $script:GhExe"
        return
    }
    Write-Host "[설치] F:\GitHub\cli 에 GitHub CLI 다운로드 중..."
    $dlDir = Join-Path $script:GitHubRoot "downloads"
    Ensure-Directory $dlDir
    Ensure-Directory (Join-Path $script:GhCliRoot "bin")
    Ensure-Directory $script:GhConfigDir

    $version = "2.94.0"
    $zipName = "gh_${version}_windows_amd64.zip"
    $zipPath = Join-Path $dlDir $zipName
    $uri = "https://github.com/cli/cli/releases/download/v${version}/$zipName"

    if (-not (Test-Path $zipPath)) {
        Invoke-WebRequest -Uri $uri -OutFile $zipPath -UseBasicParsing
    }

    $extractTemp = Join-Path $dlDir "extract"
    if (Test-Path $extractTemp) { Remove-Item $extractTemp -Recurse -Force }
    Expand-Archive -Path $zipPath -DestinationPath $extractTemp -Force

    $srcGh = Join-Path $extractTemp "bin\gh.exe"
    if (-not (Test-Path $srcGh)) {
        $found = Get-ChildItem $extractTemp -Recurse -Filter "gh.exe" | Select-Object -First 1
        if (-not $found) { throw "gh.exe를 zip에서 찾을 수 없습니다: $zipPath" }
        $srcGh = $found.FullName
    }
    Copy-Item -Path $srcGh -Destination $script:GhExe -Force
    Write-Host "[OK] GitHub CLI 설치 완료: $script:GhExe"
}

function Ensure-GitConfigOnF {
    Ensure-Directory (Split-Path $script:GitConfigFile -Parent)
    Ensure-Directory $script:GhConfigDir

    if (-not (Test-Path $script:GitConfigFile)) {
        @"
[init]
	defaultBranch = main
[safe]
	directory = F:/3D MIND
[credential]
	helper = store --file F:/GitHub/config/git-credentials
"@ | Set-Content -Path $script:GitConfigFile -Encoding UTF8
        Write-Host "[OK] Git 설정 파일 생성: $script:GitConfigFile"
    } else {
        Write-Host "[OK] Git 설정 파일 이미 있음: $script:GitConfigFile"
        $cfg = Get-Content $script:GitConfigFile -Raw
        if ($cfg -notmatch "safe\.directory") {
            Add-Content -Path $script:GitConfigFile -Value "`n[safe]`n`tdirectory = F:/3D MIND"
            Write-Host "[OK] safe.directory 추가 (외장하드 F:)"
        }
    }
}

function Ensure-GitRepo {
    if (-not (Test-Path (Join-Path $script:GameRoot ".git"))) {
        Invoke-FGit init -b main
        Write-Host "[OK] Git 저장소 초기화"
    } else {
        Write-Host "[OK] Git 저장소 이미 있음"
    }

    $localName = Invoke-FGit config --local user.name 2>$null
    if (-not $localName) {
        Invoke-FGit config --local user.name "3D MIND"
        Invoke-FGit config --local user.email "3d-mind@users.noreply.github.com"
    }

    Invoke-FGit add .
    $status = Invoke-FGit status --porcelain
    if ($status) {
        Invoke-FGit commit -m "Add continuous space minesweeper game for GitHub Pages"
        Write-Host "[OK] 커밋 완료"
    } else {
        Write-Host "[OK] 커밋할 변경 없음"
    }
}

function Parse-RepoSpec {
    param(
        [string]$RepoUrl,
        [string]$RepoName
    )

    if ($RepoUrl) {
        $u = $RepoUrl.Trim().TrimEnd('/')
        if ($u -match 'github\.com[:/]([^/]+)/([^/.]+)') {
            $owner = $matches[1]
            $name  = $matches[2] -replace '\.git$', ''
            return @{
                Owner = $owner
                Name  = $name
                Url   = "https://github.com/$owner/$name.git"
                Full  = "$owner/$name"
            }
        }
        if ($u -match '^([^/]+)/([^/]+)$') {
            $owner = $matches[1]
            $name  = $matches[2] -replace '\.git$', ''
            return @{
                Owner = $owner
                Name  = $name
                Url   = "https://github.com/$owner/$name.git"
                Full  = "$owner/$name"
            }
        }
        throw "저장소 주소 형식을 확인해 주세요: $RepoUrl`n예) https://github.com/아이디/저장소이름  또는  아이디/저장소이름"
    }

    if ($RepoName) {
        $name = $RepoName.Trim().TrimEnd('/')
        $user = & $script:GhExe api user -q .login
        if (-not $user) { throw "GitHub 로그인이 필요합니다. deploy.ps1 을 먼저 실행해 로그인하세요." }
        return @{
            Owner = $user
            Name  = $name
            Url   = "https://github.com/$user/$name.git"
            Full  = "$user/$name"
        }
    }

    throw "RepoUrl 또는 RepoName 을 지정해 주세요."
}

function Ensure-GhAuth {
    $env:GH_CONFIG_DIR = $script:GhConfigDir
    $prevEap = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    & $script:GhExe auth status 2>&1 | Out-Null
    $authed = ($LASTEXITCODE -eq 0)
    $ErrorActionPreference = $prevEap

    if (-not $authed) {
        Write-Host ""
        Write-Host "GitHub 로그인이 필요합니다. 브라우저 창이 열리면 승인해 주세요." -ForegroundColor Yellow
        Write-Host "설정·토큰 저장 위치: F:\GitHub\config\gh"
        Write-Host ""
        & $script:GhExe auth login --hostname github.com --git-protocol https --web
        if ($LASTEXITCODE -ne 0) {
            throw "GitHub 로그인에 실패했습니다. 터미널에서 다시 실행하세요: F:\3D MIND\scripts\deploy.ps1"
        }
    } else {
        Write-Host "[OK] GitHub 로그인됨 (F:\GitHub\config\gh)"
        & $script:GhExe auth status
    }
}

function Ensure-RemoteAndPush {
    param(
        [hashtable]$Spec,
        [bool]$CreateIfMissing
    )

    $remotes = @(Invoke-FGit remote 2>$null)
    if ($remotes -contains "origin") {
        $current = (Invoke-FGit remote get-url origin).Trim()
        if ($current -ne $Spec.Url) {
            Invoke-FGit remote set-url origin $Spec.Url
            Write-Host "[OK] origin 주소 변경 → $($Spec.Url)"
        } else {
            Write-Host "[OK] origin 이미 연결됨 → $($Spec.Url)"
        }
    } else {
        Invoke-FGit remote add origin $Spec.Url
        Write-Host "[OK] origin 추가 → $($Spec.Url)"
    }

    $prevEap = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    & $script:GhExe repo view $Spec.Full 2>&1 | Out-Null
    $repoExists = ($LASTEXITCODE -eq 0)
    $ErrorActionPreference = $prevEap

    if (-not $repoExists -and $CreateIfMissing) {
        & $script:GhExe repo create $Spec.Name --public --source $script:GameRoot --remote origin --description "연속 공간 지뢰찾기 — 브라우저 Canvas 게임" --push
        if ($LASTEXITCODE -ne 0) { throw "GitHub 저장소 생성에 실패했습니다." }
        Write-Host "[OK] GitHub 저장소 생성: $($Spec.Full)"
        return
    }

    if (-not $repoExists) {
        throw "GitHub에서 저장소를 찾을 수 없습니다: $($Spec.Full)`n주소가 맞는지, 로그인 계정에 권한이 있는지 확인하세요."
    }

    Write-Host "[OK] 기존 저장소 사용: $($Spec.Full)"

    Invoke-FGit push -u origin main 2>$null
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[안내] 원격에 기존 파일(README 등)이 있을 수 있어 병합 후 다시 push 합니다..." -ForegroundColor Yellow
        Invoke-FGit pull origin main --allow-unrelated-histories --no-edit
        if ($LASTEXITCODE -ne 0) {
            Invoke-FGit pull origin main --rebase
        }
        Invoke-FGit push -u origin main
        if ($LASTEXITCODE -ne 0) {
            throw "push 실패. GitHub 저장소가 비어 있는지, 브랜치 이름이 main 인지 확인하세요."
        }
    }
    Write-Host "[OK] push 완료 → origin/main"
}

function Enable-GitHubPages {
    param([hashtable]$Spec)
    if ($SkipPages) { return }
    $prevEap = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    & $script:GhExe api "repos/$($Spec.Full)/pages" -X POST -f "build_type=legacy" -f "source[branch]=main" -f "source[path]=/" 2>&1 | Out-Null
    $ok = ($LASTEXITCODE -eq 0)
    $ErrorActionPreference = $prevEap
    if ($ok) {
        Write-Host "[OK] GitHub Pages 활성화 (main / root)"
    } else {
        Write-Host "[안내] Pages가 이미 설정되었거나 권한이 필요할 수 있습니다."
        Write-Host "       GitHub → $($Spec.Full) → Settings → Pages → Branch: main, Folder: /(root)"
    }
    Write-Host ""
    Write-Host "플레이 URL: https://$($Spec.Owner).github.io/$($Spec.Name)/"
}

# --- 실행 ---
Write-Host "=== F: 드라이브 배포 (게임: $script:GameRoot) ===" -ForegroundColor Cyan

if (-not (Test-Path $script:GitExe)) {
    throw "F:\Unity\PortableGit\cmd\git.exe 가 없습니다. Unity PortableGit을 F 드라이브에 유지해 주세요."
}
Write-Host "[OK] Git: $script:GitExe"

Ensure-GitHubCliOnF
Ensure-GitConfigOnF
Use-FDriveToolchain

Ensure-GitRepo
Ensure-GhAuth

if ($RepoUrl) { $UseExisting = $true }
$repoSpec = Parse-RepoSpec -RepoUrl $RepoUrl -RepoName $(if ($UseExisting) { "" } else { $RepoName })
Ensure-RemoteAndPush -Spec $repoSpec -CreateIfMissing:(-not $UseExisting)
Enable-GitHubPages -Spec $repoSpec

Write-Host ""
Write-Host "완료. README 상단 플레이 링크를 아래 주소로 바꾸면 됩니다:" -ForegroundColor Green
Write-Host "https://$($repoSpec.Owner).github.io/$($repoSpec.Name)/"
