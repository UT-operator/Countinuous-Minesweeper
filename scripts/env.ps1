# F: 외장하드 경로 — 게임·Git·GitHub 설정을 모두 F 드라이브에 둡니다.
$script:FDriveRoot   = "F:\"
$script:GameRoot     = "F:\3D MIND"
$script:GitHome      = "F:\Unity\PortableGit"
$script:GitExe       = Join-Path $script:GitHome "cmd\git.exe"
$script:GitHubRoot   = "F:\GitHub"
$script:GhCliRoot    = Join-Path $script:GitHubRoot "cli"
$script:GhExe        = Join-Path $script:GhCliRoot "bin\gh.exe"
$script:GitConfigFile = Join-Path $script:GitHubRoot "config\gitconfig"
$script:GhConfigDir  = Join-Path $script:GitHubRoot "config\gh"

function Test-FDriveToolchain {
    if (-not (Test-Path $script:GitExe)) {
        throw "F 드라이브 Git을 찾을 수 없습니다: $script:GitExe"
    }
    if (-not (Test-Path $script:GhExe)) {
        throw "F 드라이브 GitHub CLI를 찾을 수 없습니다: $script:GhExe`nscripts\deploy.ps1 을 먼저 실행해 설치하세요."
    }
}

function Use-FDriveToolchain {
    Test-FDriveToolchain
    $gitCmd = Join-Path $script:GitHome "cmd"
    $ghBin  = Join-Path $script:GhCliRoot "bin"
    $env:PATH = "$gitCmd;$ghBin;" + $env:PATH
    $env:GIT_CONFIG_GLOBAL = $script:GitConfigFile
    $env:GH_CONFIG_DIR = $script:GhConfigDir
    $env:XDG_CONFIG_HOME = Join-Path $script:GitHubRoot "config"
}

function Invoke-FGit {
    param(
        [Parameter(ValueFromRemainingArguments = $true)]
        [string[]]$GitCommand
    )
    & $script:GitExe -C $script:GameRoot @GitCommand
}

function Invoke-FGh {
    param([Parameter(ValueFromRemainingArguments = $true)][string[]]$Args)
    & $script:GhExe @Args
}
