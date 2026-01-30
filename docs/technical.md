# Technical Deep Dive / 기술 심화

> This document explains the technical details of Korean input on Linux.  
> 이 문서는 Linux 한글 입력의 기술적 세부 사항을 설명합니다.

---

## Table of Contents / 목차

- [Terminology / 용어 정리](#terminology--용어-정리)
- [Input Path Comparison / 입력 경로 비교](#input-path-comparison--입력-경로-비교)
- [text-input Protocol Versions / text-input 프로토콜 버전](#text-input-protocol-versions--text-input-프로토콜-버전)
- [Virtual Keyboard vs Environment Variables / 가상 키보드 vs 환경변수](#virtual-keyboard-vs-environment-variables--가상-키보드-vs-환경변수)
- [Root Cause Summary / 핵심 원인 요약](#root-cause-summary--핵심-원인-요약)
- [Runtime Environment Characteristics / 실행 환경별 특징](#runtime-environment-characteristics--실행-환경별-특징)
- [Environment Variables Reference / 환경변수 상세](#environment-variables-reference--환경변수-상세)

---

## Terminology / 용어 정리

| Term / 용어 | Description / 설명 |
|:-----|:-----|
| **Input Method (IM)** | Software for inputting characters that require composition (Korean, Chinese, Japanese). Examples: kime, fcitx5, ibus. / 한글, 중국어, 일본어 등 조합이 필요한 문자를 입력하기 위한 소프트웨어. |
| **Input Method Framework** | Framework for IMEs to communicate with apps. ibus and fcitx5 serve as both framework and IME. / 입력기가 앱과 통신하기 위한 프레임워크. ibus, fcitx5는 프레임워크이자 입력기 역할을 겸함. |
| **XIM (X Input Method)** | Input method protocol used in X11. All X11 apps use it uniformly. / X11에서 사용하는 입력기 프로토콜. 모든 X11 앱이 동일하게 사용. |
| **text-input** | Wayland protocol for apps to inform the compositor about text input state. Versions v1, v2, v3 exist. / Wayland에서 앱이 컴포지터에게 텍스트 입력 상태를 알리는 프로토콜. v1, v2, v3 버전 존재. |
| **input-method** | Wayland protocol for IMEs to communicate with the compositor. / Wayland에서 입력기가 컴포지터와 통신하는 프로토콜. |
| **Virtual Keyboard** | Method where the compositor (KDE, GNOME) manages the IME. / 컴포지터(KDE, GNOME 등)가 입력기를 관리하는 방식. |
| **GTK_IM_MODULE** | Environment variable specifying which input module GTK apps should use. / GTK 앱이 사용할 입력기 모듈을 지정하는 환경변수. |
| **QT_IM_MODULE** | Environment variable specifying which input module Qt apps should use. / Qt 앱이 사용할 입력기 모듈을 지정하는 환경변수. |
| **XMODIFIERS** | Environment variable specifying XIM input method for X11/XWayland apps. Format: `@im=kime`. / X11/XWayland 앱에서 XIM 입력기를 지정하는 환경변수. |

---

## Input Path Comparison / 입력 경로 비교

### X11 Environment / X11 환경

| Item / 항목 | Description / 내용 |
|:-----|:-----|
| **Input Path / 입력 경로** | App → XIM Protocol → IME Daemon / 앱 → XIM 프로토콜 → 입력기 데몬 |
| **Characteristics / 특징** | All apps use the same XIM protocol / 모든 앱이 동일한 XIM 프로토콜 사용 |
| **Configuration / 설정** | Single setting: `XMODIFIERS=@im=kime` / 하나로 전체 설정 |
| **Advantage / 장점** | Simple and unified structure / 단순하고 통일된 구조 |

### Wayland Environment / Wayland 환경

**① Wayland Native Apps (Qt6, GTK4, etc.) / Wayland 네이티브 앱**

| Item / 항목 | Description / 내용 |
|:-----|:-----|
| **Input Path / 입력 경로** | App → text-input-v3 → Compositor → input-method-v2 → IME |
| **Characteristics / 특징** | Compositor mediates input method / 컴포지터가 입력기를 중개 |
| **Configuration / 설정** | System Settings → Virtual Keyboard → Select IME / 시스템 설정 → 가상 키보드 → 입력기 선택 |

**② XWayland Apps (X11 apps running on Wayland) / XWayland 앱**

| Item / 항목 | Description / 내용 |
|:-----|:-----|
| **Input Path / 입력 경로** | App → XIM → XWayland → kime-xim etc. |
| **Characteristics / 특징** | **Completely separate** from Wayland input path / Wayland 입력 경로와 **완전히 분리됨** |
| **Configuration / 설정** | `XMODIFIERS=@im=kime` environment variable required / 환경변수 필요 |
| **Note / 주의** | Requires separate XIM daemon (kime-xim, fcitx5, etc.) / 별도의 XIM 데몬 필요 |

> **Key Point / 핵심:** On Wayland, native apps and XWayland apps use **different input paths**.  
> Wayland에서는 네이티브 앱과 XWayland 앱이 **서로 다른 입력 경로**를 사용합니다.

---

## text-input Protocol Versions / text-input 프로토콜 버전

| Version | Status / 상태 | Features / 특징 |
|:--------|:-------|:---------|
| **text-input-v1** | Deprecated / 폐기됨 | For early weston. Rarely used. / weston 초기 버전용. 거의 사용 안 함. |
| **text-input-v2** | In use / 사용 중 | Mainly used by GNOME. Some feature limitations. / GNOME에서 주로 사용. 일부 기능 제한. |
| **text-input-v3** | Current standard / 현재 표준 | Used by KDE, wlroots-based compositors. Most complete feature set. / KDE, wlroots 계열에서 사용. 가장 완전한 기능. |

**Problem / 문제점:** Input availability depends on which version the app/toolkit supports.  
앱/툴킷이 어떤 버전을 지원하는지에 따라 입력 가능 여부가 달라짐.

---

## Virtual Keyboard vs Environment Variables / 가상 키보드 vs 환경변수

There are two ways to configure IME on Wayland.  
Wayland에서 입력기를 설정하는 두 가지 방식이 있습니다.

### 1. Virtual Keyboard Method (Recommended) / 가상 키보드 방식 (권장)

| Step | Description / 설명 |
|:-----|:------------|
| 1 | Compositor (KDE/GNOME) directly manages IME / 컴포지터가 입력기를 직접 관리 |
| 2 | System Settings → Virtual Keyboard → Select IME / 시스템 설정 → 가상 키보드 → 입력기 선택 |
| 3 | App → text-input-v3 → Compositor → input-method-v2 → IME |

**Pros / 장점:**
- Integrated with compositor, stable / 컴포지터와 통합되어 안정적
- Works perfectly with Wayland native apps / Wayland 네이티브 앱에서 완벽 작동
- GUI management in system settings / 시스템 설정에서 GUI로 관리

**Cons / 단점:**
- XWayland apps need separate handling / XWayland 앱은 별도 처리 필요
- Limited to IMEs supported by compositor / 컴포지터가 지원하는 입력기만 사용 가능

### 2. Environment Variable Method / 환경변수 방식

```bash
# ~/.config/environment.d/ime.conf
GTK_IM_MODULE=kime
QT_IM_MODULE=kime
XMODIFIERS=@im=kime
```

**Pros / 장점:**
- Applies to all apps uniformly / 모든 앱에 일괄 적용
- Compositor-independent / 컴포지터 독립적

**Cons / 단점:**
- Causes "input method conflict" warning on KDE / KDE에서 "입력 방식 충돌" 경고 발생
- May bypass Wayland native path / Wayland 네이티브 경로를 우회할 수 있음
- Unexpected behavior in some apps / 일부 앱에서 예상치 못한 동작

---

## Root Cause Summary / 핵심 원인 요약

| Cause / 원인 | Description / 설명 |
|:------|:------------|
| **Delayed Standardization / 표준화 지연** | `text-input` protocol standardized long after Wayland's release / Wayland 출시 후 한참 뒤에 표준화 |
| **Protocol Fragmentation / 프로토콜 파편화** | v1 → v2 → v3 changes led to varying support levels / 버전 변경으로 앱/툴킷별 지원 수준 상이 |
| **Dual Paths / 이중 경로** | Wayland native and XWayland use completely different input paths / 완전히 다른 입력 경로 사용 |
| **Toolkit-specific Impl / 툴킷별 구현** | Qt, GTK, Electron each handle input differently / 각각 다른 방식으로 입력 처리 |
| **Compositor Differences / 컴포지터별 차이** | KDE, GNOME, wlroots support different protocol versions/methods / 다른 프로토콜 버전/방식 지원 |

---

## Runtime Environment Characteristics / 실행 환경별 특징

| Environment / 환경 | Description / 설명 | Input Path / 입력 경로 | Korean Input / 한글 입력 |
|:------------|:------------|:-----------|:-------------|
| **Wayland Native** | Modern toolkits (Qt6, GTK4). Direct compositor communication. / 최신 툴킷. 컴포지터와 직접 통신. | text-input-v3 → compositor → IME | ✅ Works / 정상 |
| **XWayland** | Compatibility layer for X11 apps on Wayland. / X11 앱을 Wayland에서 실행하는 호환 레이어. | XIM → kime-xim etc. | ⚠️ XIM daemon needed / 데몬 필요 |
| **Chromium / Chrome** | Wayland support via Ozone platform layer. / Ozone 플랫폼 레이어로 Wayland 지원. | text-input-v3 in Wayland mode | ✅ Wayland mode recommended / 권장 |
| **Electron** | Chromium-based app framework. Wayland/XWayland mode varies by version. / 버전에 따라 다름. | 31+ Wayland, older XWayland | ⚠️ Version dependent / 버전 의존 |
| **Gamescope** | Valve's micro compositor. Steam Deck default. / Valve의 마이크로 컴포지터. | Internally uses XWayland | ❌ Unsupported / 미지원 |
| **Flatpak** | Sandbox blocks system IME plugin access. / 샌드박스로 접근 차단. | Needs host IME access | ⚠️ Override needed / 필요 |
| **Wine / Proton** | Own input handling. IME not implemented in Wayland driver. / 자체 구현. | Own impl | ❌ Unsupported / 미지원 |
| **Custom UI** | Blender, Unity with custom window systems. / 자체 윈도우 시스템. | Standard protocols not implemented | ❌ Unsupported / 미지원 |

> **Gamescope Note / 참고:** Gamescope is a compositor optimized for gaming performance and does not support text-input protocol.  
> Steam Deck에서 한글 입력이 필요한 경우, 데스크톱 모드로 전환하여 KDE Plasma에서 입력해야 합니다.

---

## Environment Variables Reference / 환경변수 상세

| Variable / 변수 | Target / 대상 | Example Values / 예시 | Description / 설명 |
|:---------|:-------|:---------------|:------------|
| `GTK_IM_MODULE` | GTK apps | `kime`, `fcitx`, `ibus` | Specifies GTK input module. fcitx5 uses `fcitx`. / GTK 입력 모듈 지정. |
| `QT_IM_MODULE` | Qt apps | `kime`, `fcitx`, `ibus` | Specifies Qt input module. fcitx5 uses `fcitx`. / Qt 입력 모듈 지정. |
| `XMODIFIERS` | X11/XWayland | `@im=kime` | Specifies XIM input method / XIM 입력기 지정 |
| `GLFW_IM_MODULE` | GLFW apps | `ibus` | For GLFW library. Used by some games. / 일부 게임에서 사용. |
| `SDL_IM_MODULE` | SDL apps | `kime`, `fcitx`, `ibus` | For SDL library. Used by games, emulators. / 게임, 에뮬레이터에서 사용. |

---

## References / 참고 자료

- [Wayland text-input-v3](https://wayland.app/protocols/text-input-unstable-v3)
- [Wayland input-method-v2](https://wayland.app/protocols/input-method-unstable-v2)
- [Arch Wiki - Wayland](https://wiki.archlinux.org/title/Wayland)
- [Arch Wiki - Input method](https://wiki.archlinux.org/title/Input_method)

---

[← Back to Main / 메인으로 돌아가기](../README.md)
