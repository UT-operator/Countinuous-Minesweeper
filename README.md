# 연속 공간 지뢰찾기

> 칸이 없는 **연속 2D 공간**에서 스캔·깃발로 지뢰를 추적하는 브라우저 지뢰찾기 게임입니다.

[![Play Game](https://img.shields.io/badge/Play-연속_공간_지뢰찾기-2d6cdf?style=for-the-badge)](https://YOUR_GITHUB_USERNAME.github.io/YOUR_REPO_NAME/)
[![HTML5](https://img.shields.io/badge/HTML5-Canvas-E34F26?style=flat-square&logo=html5&logoColor=white)](index.html)
[![No Build](https://img.shields.io/badge/Build-불필요-success?style=flat-square)]()

---

## 플레이하기

배포 후 아래 주소에서 바로 플레이할 수 있습니다.

**`https://YOUR_GITHUB_USERNAME.github.io/YOUR_REPO_NAME/`**

> 저장소를 GitHub Pages에 연결한 뒤, `YOUR_GITHUB_USERNAME`과 `YOUR_REPO_NAME`을 본인 계정·저장소 이름으로 바꿔 주세요.

로컬에서 테스트하려면 `index.html`을 브라우저로 열거나, 간단한 로컬 서버를 사용하세요.

```bash
# Python이 설치되어 있다면 (프로젝트 루트에서)
python -m http.server 8080
# 브라우저에서 http://localhost:8080 접속
```

---

## 스크린샷

### 게임 플레이

연속 공간을 클릭해 스캔하고, 오른쪽 패널에서 진행 상황을 확인합니다.

![게임 플레이 화면](docs/screenshots/gameplay.svg)

### 스캔 & 위험도

스캔 지점의 **색**은 가장 가까운 지뢰까지의 거리를, **숫자**는 스캔 반지름 안의 지뢰 개수를 나타냅니다.

![스캔 위험도](docs/screenshots/scan-mechanics.svg)

### 승리 화면

승리 또는 게임 오버 시 배경이 부드럽게 밝아져 결과를 한눈에 확인할 수 있습니다.

![승리 화면](docs/screenshots/victory.svg)

---

## 게임 소개

전통적인 격자 지뢰찾기와 달리, 이 게임은 **700×455 크기의 연속 평면** 위에 지뢰가 무작위로 배치됩니다. 플레이어는 정해진 칸을 열지 않고, 원하는 위치를 **스캔**해 주변 정보를 수집합니다.

- 스캔 반지름 안의 **지뢰 개수**와 **가장 가까운 지뢰 거리**를 기반으로 위험도를 색으로 표시합니다.
- **폭발 반지름** 안을 스캔하면 즉시 게임 오버입니다.
- 지뢰 밀도 슬라이더로 난이도를 조절할 수 있습니다.

---

## 조작법

| 입력 | 동작 |
|------|------|
| **좌클릭** | 해당 위치 스캔 (스캔 반지름 내 정보 수집) |
| **우클릭** | 깃발 꽂기 (지뢰 위치 추정) |
| **Shift + 좌클릭** | 깃발 꽂기 (우클릭과 동일) |
| **마우스 이동** | 스캔 전 미리보기 링 표시 |
| **새 게임** 버튼 | 지뢰·목표를 새로 생성 |

### 스캔 시 표시되는 정보

- **파란색**에 가까울수록 상대적으로 안전
- **빨간색**에 가까울수록 지뢰에 가까움
- 점 옆 **숫자**: 스캔 반지름 내 지뢰 개수
- **빨간 실선 링**: 폭발 반지름 (이 안을 스캔하면 패배)
- **점선 링**: 스캔 반지름

---

## 승리 & 패배 조건

### 승리 A — 안전 지역 탐사

맵에 미리 샘플링된 **안전 체크포인트**(초록 점, 최대 100개)를 스캔 반지름으로 모두 덮으면 승리합니다.

### 승리 B — 정확한 깃발

지뢰 근처에 **정확한 깃발**을 매 판 무작위로 정해지는 목표 수(20~50개, 지뢰 수 이하)만큼 꽂으면 승리합니다.

### 패배

- **폭발 반지름** 안을 스캔한 경우
- 깃발을 **연속 3번** 잘못 꽂은 경우

---

## 기술 스택

| 항목 | 내용 |
|------|------|
| 언어 | HTML5, CSS3, Vanilla JavaScript |
| 렌더링 | Canvas 2D API |
| 빌드 도구 | **없음** (단일 `index.html`, 별도 `npm install` 불필요) |
| 외부 의존성 | 없음 (CDN·이미지·폰트 로드 없음) |

---

## 프로젝트 구조

```
.
├── index.html              # 게임 메인 파일 (GitHub Pages 진입점)
├── README.md
├── .gitignore
├── scripts/
│   ├── env.ps1
│   └── deploy.ps1
└── docs/
    └── screenshots/        # README용 스크린샷
        ├── gameplay.svg
        ├── scan-mechanics.svg
        └── victory.svg
```

---

```
F:\
├── 3D MIND\                    # 게임 프로젝트 (이 저장소)
│   ├── index.html
│   ├── scripts\
│   │   ├── env.ps1             # F: 드라이브 Git/gh 경로
│   │   ├── deploy.ps1          # GitHub 배포 자동화
│   │   └── link-repo.ps1       # 기존 저장소에 연결
│   └── ...
├── Unity\PortableGit\          # Git (이미 설치됨 — 재설치 안 함)
└── GitHub\
    ├── cli\bin\gh.exe          # GitHub CLI (없을 때만 deploy가 설치)
    ├── config\gitconfig        # Git 전역 설정 (F:에 저장)
    ├── config\gh\              # GitHub 로그인·토큰 (F:에 저장)
    └── downloads\              # gh 설치 zip (재다운로드 방지)
```

---

## F: 외장하드 배포 (권장)

게임·Git·GitHub 설정을 **모두 F 드라이브**에 두도록 구성되어 있습니다.  
이미 있는 도구는 다시 설치하지 않습니다.

| 항목 | F: 경로 |
|------|---------|
| 게임 | `F:\3D MIND` |
| Git | `F:\Unity\PortableGit\cmd\git.exe` |
| GitHub CLI | `F:\GitHub\cli\bin\gh.exe` |
| Git 설정 | `F:\GitHub\config\gitconfig` |
| GitHub 로그인 | `F:\GitHub\config\gh` |

PowerShell에서 한 번 실행하면 **커밋 → GitHub push → Pages 활성화**까지 진행합니다.

```powershell
F:\3D MIND\scripts\deploy.ps1
```

처음 실행 시 브라우저로 GitHub 로그인 창이 열립니다. 승인하면 토큰이 `F:\GitHub\config\gh`에 저장됩니다.

저장소 이름을 바꾸려면:

```powershell
F:\3D MIND\scripts\deploy.ps1 -RepoName "원하는-저장소-이름"
```

### 이미 만든 GitHub 저장소에 연결하기

GitHub에 **빈 저장소를 이미 만들어 둔 경우**, 아래처럼 **저장소 주소만 넣어** 실행하면 됩니다.

```powershell
# 전체 URL
F:\3D MIND\scripts\link-repo.ps1 -RepoUrl "https://github.com/내아이디/내저장소"

# 또는 짧은 형식
F:\3D MIND\scripts\link-repo.ps1 -RepoUrl "내아이디/내저장소"
```

`deploy.ps1`에서도 동일합니다:

```powershell
F:\3D MIND\scripts\deploy.ps1 -RepoUrl "내아이디/내저장소" -UseExisting
```

**하는 일**

1. `origin`을 해당 저장소 URL로 설정 (이미 있으면 주소만 변경)
2. 로컬 변경사항 커밋 후 `main` 브랜치로 push
3. 원격에 README 등이 있으면 자동 병합 후 다시 push
4. GitHub Pages 활성화 시도

**수동으로 연결하려면** (PowerShell, F: Git 사용):

```powershell
$env:GIT_CONFIG_GLOBAL = "F:\GitHub\config\gitconfig"
$git = "F:\Unity\PortableGit\cmd\git.exe"

# origin 설정 (이미 있으면 set-url)
& $git -C "F:\3D MIND" remote add origin "https://github.com/내아이디/내저장소.git"
# & $git -C "F:\3D MIND" remote set-url origin "https://github.com/내아이디/내저장소.git"

& $git -C "F:\3D MIND" push -u origin main
```

**GitHub Pages** (웹에서 한 번만):

1. 저장소 → **Settings** → **Pages**
2. **Branch**: `main`, **Folder**: `/ (root)` → Save
3. 플레이 주소: `https://내아이디.github.io/내저장소/`

> `index.html`이 저장소 **루트**에 있어야 Pages에서 게임이 열립니다. (이미 `F:\3D MIND\index.html`에 있음)

---

## GitHub Pages 배포 방법 (수동)

1. GitHub에 새 저장소를 만듭니다.
2. 이 프로젝트 파일을 저장소 루트에 push합니다. (`index.html`이 루트에 있어야 합니다.)
3. 저장소 **Settings → Pages**로 이동합니다.
4. **Build and deployment → Source**에서 **Deploy from a branch**를 선택합니다.
5. **Branch**를 `main`(또는 `master`) / **`/(root)`** 로 설정 후 Save합니다.
6. 1~2분 후 `https://<사용자명>.github.io/<저장소명>/` 에서 게임이 열립니다.

### 빌드 스크립트 관련

이 프로젝트는 Vite·Webpack 등 **빌드 도구를 사용하지 않습니다**.  
`package.json`이 없으며, `npm run build` 단계 없이 **정적 HTML을 그대로 배포**하면 됩니다.

---

## 로컬 개발

파일을 수정한 뒤 브라우저에서 `index.html`을 새로고침하면 바로 반영됩니다.  
게임 로직·스타일·UI는 모두 `index.html` 한 파일에 포함되어 있습니다.

---

## 라이선스

이 프로젝트는 자유롭게 플레이·수정·배포할 수 있습니다.  
배포 시 README의 플레이 링크 배지 URL만 본인 GitHub Pages 주소로 갱신해 주세요.
