# 이미 만든 GitHub 저장소에 로컬 게임을 연결해 push 합니다.
# 사용 예:
#   F:\3D MIND\scripts\link-repo.ps1 -RepoUrl "https://github.com/내아이디/내저장소"
#   F:\3D MIND\scripts\link-repo.ps1 -RepoUrl "내아이디/내저장소"
param(
    [Parameter(Mandatory = $true)]
    [string]$RepoUrl,
    [switch]$SkipPages
)

$params = @{
    RepoUrl     = $RepoUrl
    UseExisting = $true
}
if ($SkipPages) { $params.SkipPages = $true }

& "$PSScriptRoot\deploy.ps1" @params
