<div align="center">

# Hangul-fixer

### Linux 한글 입력 가이드

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)
[![Linux](https://img.shields.io/badge/Linux-FCC624?logo=linux&logoColor=black)]()

**Linux 환경 한글 입력 문제의 원인 분석과 앱별 호환성/해결 정보**

[원인 분석](#-원인-분석) • [호환성](#-호환성) • [입력기](#-입력기) • [진단](#-진단) • [기여](#-기여)

[English](README.md) | **한국어**

</div>

---

> 📢 **여러분의 제보가 필요합니다!**  
> Linux에서 한글 입력이 안 되나요? 특정 앱에서 한글이 안 쳐지나요?  
> **언제든 [Issue를 열어주세요](../../issues/new)!** 작은 제보 하나가 Linux 한글 입력 환경 개선에 큰 도움이 됩니다.  
> 형식 없이 문제 상황, 환경, 앱 이름만 적어주셔도 충분합니다. 나머지는 저희가 정리할게요!

---

## 🎯 개요

Linux에서 한글 입력은 디스플레이 서버, 툴킷, 앱 종류에 따라 작동 여부가 달라집니다.  
특히 X11에서 Wayland로의 전환 과정에서 많은 호환성 문제가 발생하고 있습니다.

| 문제 | Hangul-fixer 제공 내용 |
|------|----------------------|
| 어떤 앱은 되고 어떤 앱은 안 됨 | 앱별 호환성 표 |
| X11 vs Wayland 차이를 모르겠음 | 디스플레이 서버별 입력 구조 분석 |
| 입력기 선택이 어려움 | kime, fcitx5, ibus 비교 |
| 내 환경이 맞게 설정됐는지 모름 | 자동 진단 스크립트 |

### 🚀 프로젝트 목표

이 프로젝트는 **Linux 한글 입력 환경의 표준화**를 목표로 합니다.

**현재 상황:**
- 배포판, DE, 앱 조합에 따라 한글 입력 설정 방법이 제각각
- 문제 발생 시 원인 파악이 어렵고, 해결책이 파편화되어 있음
- 커뮤니티에 케이스별 데이터가 체계적으로 축적되지 않음

**우리가 하려는 것:**
1. **케이스 수집** — 다양한 환경(배포판 × DE × 앱 × 입력기)의 작동 여부 데이터 축적
2. **원인 분석** — 수집된 데이터를 바탕으로 문제의 근본 원인 파악
3. **표준화 제안** — 환경별 권장 설정 방법 정립
4. **입력기 개선** — 분석 결과를 입력기 프로젝트에 피드백

### 🎯 장기 비전: kime

이 프로젝트는 [kime](https://github.com/Riey/kime)을 중심으로 기여하며 발전시키고자 합니다.

- 다양한 케이스에서 수집된 데이터로 kime의 호환성 개선에 기여
- kime이 아닌 다른 입력기 데이터도 분석하여 공통 문제점 파악
- 궁극적으로 **kime이 여러 Linux 배포판에서 기본 한글 입력기**로 채택되는 것을 목표

> 💡 **기여 방법:** 여러분의 환경에서 한글 입력이 되는지/안 되는지 제보해주세요.  
> 작은 데이터 하나가 Linux 한글 입력 생태계를 개선하는 데 큰 도움이 됩니다.

---

## 🔍 원인 분석

### 용어 정리

Linux 입력 시스템을 이해하려면 먼저 관련 용어들을 구분해야 합니다.

| 용어 | 설명 |
|:-----|:-----|
| **Input Method (IM)** | 한글, 중국어, 일본어 등 조합이 필요한 문자를 입력하기 위한 소프트웨어. kime, fcitx5, ibus 등이 해당. |
| **Input Method Framework** | 입력기가 앱과 통신하기 위한 프레임워크. ibus, fcitx5는 프레임워크이자 입력기 역할을 겸함. |
| **XIM (X Input Method)** | X11에서 사용하는 입력기 프로토콜. 모든 X11 앱이 동일하게 사용. |
| **text-input** | Wayland에서 앱이 컴포지터에게 텍스트 입력 상태를 알리는 프로토콜. v1, v2, v3 버전 존재. |
| **input-method** | Wayland에서 입력기가 컴포지터와 통신하는 프로토콜. 입력기 측에서 구현. |
| **Virtual Keyboard** | 컴포지터(KDE, GNOME 등)가 입력기를 관리하는 방식. text-input을 받아 input-method로 전달. |
| **GTK_IM_MODULE** | GTK 앱이 사용할 입력기 모듈을 지정하는 환경변수. |
| **QT_IM_MODULE** | Qt 앱이 사용할 입력기 모듈을 지정하는 환경변수. |
| **XMODIFIERS** | X11/XWayland 앱에서 XIM 입력기를 지정하는 환경변수. `@im=kime` 형식. |

### 입력 경로 비교

#### X11 환경

| 항목 | 내용 |
|:-----|:-----|
| **입력 경로** | 앱 → XIM 프로토콜 → 입력기 데몬 |
| **특징** | 모든 앱이 동일한 XIM 프로토콜 사용 |
| **설정** | `XMODIFIERS=@im=kime` 하나로 전체 설정 |
| **장점** | 단순하고 통일된 구조 |

#### Wayland 환경

**① Wayland 네이티브 앱 (Qt6, GTK4 등)**

| 항목 | 내용 |
|:-----|:-----|
| **입력 경로** | 앱 → text-input-v3 → 컴포지터 → input-method-v2 → 입력기 |
| **특징** | 컴포지터가 입력기를 중개 |
| **설정** | 시스템 설정 → 가상 키보드 → 입력기 선택 |

**② XWayland 앱 (X11용 앱을 Wayland에서 실행)**

| 항목 | 내용 |
|:-----|:-----|
| **입력 경로** | 앱 → XIM → XWayland → kime-xim 등 XIM 데몬 |
| **특징** | Wayland 입력 경로와 **완전히 분리됨** |
| **설정** | `XMODIFIERS=@im=kime` 환경변수 필요 |
| **주의** | 별도의 XIM 데몬 필요 (kime-xim, fcitx5 등) |

> **핵심:** Wayland에서는 네이티브 앱과 XWayland 앱이 **서로 다른 입력 경로**를 사용합니다.

### text-input 프로토콜 버전별 차이

| 버전 | 상태 | 특징 |
|:-----|:-----|:-----|
| **text-input-v1** | 폐기됨 | weston 초기 버전용. 거의 사용 안 함. |
| **text-input-v2** | 사용 중 | GNOME에서 주로 사용. 일부 기능 제한. |
| **text-input-v3** | 현재 표준 | KDE, wlroots 계열에서 사용. 가장 완전한 기능. |

**문제점:** 앱/툴킷이 어떤 버전을 지원하는지에 따라 입력 가능 여부가 달라짐.

### Virtual Keyboard vs 환경변수 방식

Wayland에서 입력기를 설정하는 두 가지 방식이 있습니다.

#### 1. Virtual Keyboard 방식 (권장)

| 단계 | 설명 |
|:-----|:-----|
| 1 | 컴포지터(KDE/GNOME)가 입력기를 직접 관리 |
| 2 | 시스템 설정 → 가상 키보드 → 입력기 선택 |
| 3 | 앱 → text-input-v3 → 컴포지터 → input-method-v2 → 입력기 |

**장점:**
- 컴포지터와 통합되어 안정적
- Wayland 네이티브 앱에서 완벽 작동
- 시스템 설정에서 GUI로 관리

**단점:**
- XWayland 앱은 별도 처리 필요
- 컴포지터가 지원하는 입력기만 사용 가능

#### 2. 환경변수 방식

```bash
# ~/.config/environment.d/ime.conf
GTK_IM_MODULE=kime
QT_IM_MODULE=kime
XMODIFIERS=@im=kime
```

**장점:**
- 모든 앱에 일괄 적용
- 컴포지터 독립적

**단점:**
- KDE에서 "입력 방식 충돌" 경고 발생
- Wayland 네이티브 경로를 우회할 수 있음
- 일부 앱에서 예상치 못한 동작

### 핵심 원인 요약

| 원인 | 설명 |
|:-----|:-----|
| **표준화 지연** | `text-input` 프로토콜이 Wayland 출시 후 한참 뒤에 표준화 |
| **프로토콜 파편화** | v1 → v2 → v3 변경으로 앱/툴킷별 지원 수준 상이 |
| **이중 경로** | Wayland 네이티브와 XWayland가 완전히 다른 입력 경로 사용 |
| **툴킷별 구현** | Qt, GTK, Electron 각각 다른 방식으로 입력 처리 |
| **컴포지터별 차이** | KDE, GNOME, wlroots 각각 다른 프로토콜 버전/방식 지원 |

### 실행 환경별 특징

| 환경 | 설명 | 입력 경로 | 한글 입력 |
|:-----|:-----|:---------|:---------|
| **Wayland Native** | Qt6, GTK4 등 최신 툴킷. 컴포지터와 직접 통신. | text-input-v3 → 컴포지터 → 입력기 | ✅ 대부분 정상 |
| **XWayland** | X11용 앱을 Wayland에서 실행하는 호환 레이어. | XIM → kime-xim 등 별도 데몬 | ⚠️ XIM 데몬 필요 |
| **Chromium / Chrome** | Ozone 플랫폼 레이어로 Wayland 지원. `--ozone-platform=wayland` 플래그 또는 `chrome://flags`에서 설정. | Wayland 모드 시 text-input-v3, X11 모드 시 XIM | ✅ Wayland 모드 권장 |
| **Electron** | Chromium 기반 앱 프레임워크. 버전에 따라 Wayland/XWayland 모드 다름. | 31+ Wayland 지원, 이전은 XWayland | ⚠️ 버전 의존 |
| **Gamescope** | Valve의 마이크로 컴포지터. Steam Deck 기본 환경. 게이밍 최적화. | 내부적으로 XWayland 사용 | ❌ 미지원 |
| **Flatpak** | 샌드박스로 시스템 입력기 플러그인 접근 차단. | 호스트 입력기 접근 필요 | ⚠️ override 필요 |
| **Wine / Proton** | 자체 입력 처리. Wayland 드라이버에 IME 미구현. | 자체 구현 (Linux IME 연동 안 됨) | ❌ 미지원 |
| **자체 UI** | Blender, Unity 등 자체 윈도우 시스템 사용. | 표준 프로토콜 미구현 | ❌ 미지원 |

> **Gamescope 참고:** Gamescope는 게이밍 성능 최적화를 위한 컴포지터로, text-input 프로토콜을 지원하지 않습니다.  
> Steam Deck에서 한글 입력이 필요한 경우, 데스크톱 모드로 전환하여 KDE Plasma에서 입력해야 합니다.

### 환경변수 상세

| 환경변수 | 대상 | 값 예시 | 설명 |
|:---------|:-----|:--------|:-----|
| `GTK_IM_MODULE` | GTK 앱 | `kime`, `fcitx`, `ibus` | GTK 입력 모듈 지정. fcitx5는 `fcitx` 사용. |
| `QT_IM_MODULE` | Qt 앱 | `kime`, `fcitx`, `ibus` | Qt 입력 모듈 지정. fcitx5는 `fcitx` 사용. |
| `XMODIFIERS` | X11/XWayland | `@im=kime` | XIM 입력기 지정 |
| `GLFW_IM_MODULE` | GLFW 앱 | `ibus` | GLFW 라이브러리용. 일부 게임에서 사용. |
| `SDL_IM_MODULE` | SDL 앱 | `kime`, `fcitx`, `ibus` | SDL 라이브러리용. 게임, 에뮬레이터 등에서 사용. |


---

## 📊 호환성

전체 호환성 테이블은 **[COMPATIBILITY.md](COMPATIBILITY.md)**를 참조하세요.

📊 **원본 데이터:** [data/compatibility.md](data/compatibility.md)

### 빠른 참조

| 등급 | 설명 |
|:-----|:-----|
| 🏆 **Native** | 설정 없이 즉시 작동 |
| 🥇 **Gold** | 간단한 설정으로 완벽 작동 |
| 🥈 **Silver** | 추가 설정 필요, 일부 제한 |
| 🥉 **Bronze** | 부분적 작동, 우회 필요 |
| ❌ **Unsupported** | 작동 불가 |

**요약:**
- ✅ KDE/GNOME 네이티브 앱: 대부분 Native
- ✅ Chromium/Electron 31+: `--ozone-platform=wayland`로 Gold
- ⚠️ Flatpak: Silver (포털 권한 필요)
- ❌ Wine/Gamescope: Unsupported

---

## ⚙️ 입력기

| | **kime** | **fcitx5** | **ibus** | **nimf** | **nabi** |
|:--|:---------|:-----------|:---------|:---------|:---------|
| **특징** | 경량, Rust 기반 | 다국어, GUI 설정 | GNOME 기본 | Qt 기반, 다국어 | 한글 전용 |
| **언어** | Rust | C++ | C | C/C++ | C |
| **Wayland** | ✅ | ✅ | ⚠️ 제한적 | ❌ | ❌ |
| **XWayland** | `kime-xim` 별도 | 자체 지원 | `ibus-daemon` | XIM 데몬 | XIM 데몬 |
| **X11** | ✅ | ✅ | ✅ | ✅ | ✅ |
| **설정 GUI** | ✅ (kime-indicator) | ✅ | ✅ | ✅ | ✅ |
| **한자 입력** | ✅ | ✅ | ✅ | ✅ | ✅ |
| **유지보수** | 활발 | 활발 | 활발 | 저조 | 저조 |
| **권장 환경** | KDE, 미니멀 | KDE, 다국어 | GNOME | X11 | X11 |

> **참고:** nimf와 nabi는 Wayland를 지원하지 않아 X11 환경에서만 사용 가능합니다.  
> Wayland 환경에서는 kime 또는 fcitx5를 권장합니다.

### 🖥️ DE별 입력기 구성 방식

데스크톱 환경마다 입력기를 설정하는 방식이 다릅니다.

| DE | 구성 방식 | 비고 |
|:---|:---------|:-----|
| **KDE Plasma** | 시스템 설정 → 가상 키보드에서 입력기 선택, 또는 환경변수 | Wayland에서는 Virtual Keyboard 방식 권장 |
| **GNOME** | `ibus` 기본 통합, 설정 → 키보드 → 입력 소스 | GNOME은 ibus와 긴밀히 통합됨 |
| **Xfce / LXQt** | 환경변수 설정 필수 (`~/.xprofile` 또는 `~/.pam_environment`) | X11 기반, XIM 사용 |
| **Sway / wlroots** | 환경변수 + 입력기 데몬 수동 실행 | `text-input-v3` 지원 |
| **Hyprland** | 환경변수 + `exec-once`로 데몬 실행 | wlroots 기반 |

**KDE Plasma 6 (Wayland) 권장 설정:**
- 시스템 설정 → 입력 장치 → 가상 키보드 → 입력기 선택 (kime, fcitx5 등)
- 또는 환경변수 방식 사용 시 KDE 알림 무시

---

## 🔧 진단

### 환경 정보 수집 스크립트

호환성 테이블에 기여하려면 환경 정보가 필요합니다:

```bash
curl -fsSL https://raw.githubusercontent.com/kernalix7/Hangul-fixer/main/scripts/collect-env-info.sh | bash
```

이 스크립트는 다음 정보를 수집합니다:
- OS, 커널, 디스플레이 서버
- 데스크톱 환경 (DE), GTK/Qt 버전
- 설치된 입력기 및 환경변수
- Wayland 프로토콜 지원 여부

### 수동 확인

```bash
echo $XDG_SESSION_TYPE                      # 세션 타입
env | grep -E "(GTK_IM|QT_IM|XMODIFIERS)"   # 환경변수
pgrep -l "kime|fcitx|ibus"                  # 데몬 상태
xlsclients                                   # XWayland 앱 확인
```

---

## 📁 프로젝트 구조

```
Hangul-fixer/
│
├── 📄 README.md                    # English
├── 📄 README.ko.md                 # 한국어
├── 📄 COMPATIBILITY.md             # 호환성 가이드 및 견본 데이터
├── 📄 CONTRIBUTING.md              # Contribution guide (EN)
├── 📄 CONTRIBUTING.ko.md           # 기여 가이드 (KO)
├── 📄 LICENSE
│
├── 📊 data/
│   └── compatibility.md             # 원본 호환성 데이터
│
└── 🔧 scripts/
    └── collect-env-info.sh         # 환경 정보 수집
```

---

## 🤝 기여

상세한 기여 가이드는 **[CONTRIBUTING.ko.md](CONTRIBUTING.ko.md)**를 참조하세요.

**기여 방법:**
- 📝 앱 호환성 제보 (`scripts/collect-env-info.sh` 실행)
- 🔧 검증된 입력기 설정 공유
- 📚 문서 개선
- 🐛 오류 수정 제보

[Issue](../../issues), [Pull Request](../../pulls), 또는 [Discussion](https://github.com/kernalix7/Hangul-fixer/discussions)으로 참여할 수 있습니다.

---

## 📚 참고 자료

- [Wayland text-input-v3](https://wayland.app/protocols/text-input-unstable-v3)
- [kime](https://github.com/Riey/kime)
- [fcitx5](https://fcitx-im.org/wiki/Fcitx_5)
- [Arch Wiki - Wayland](https://wiki.archlinux.org/title/Wayland)
- [Arch Wiki - Input method](https://wiki.archlinux.org/title/Input_method)

---

## 📄 라이선스

[MIT License](LICENSE)

---

<div align="center">

⭐ **이 프로젝트가 도움이 되었다면 Star를 눌러주세요!** ⭐

여러분의 Star가 Linux 한글 입력 환경 개선에 큰 힘이 됩니다.

[⬆ 맨 위로](#hangul-fixer)

</div>
