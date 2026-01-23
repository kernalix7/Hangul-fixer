# App Compatibility Data / 앱 호환성 데이터

> **Note:** This file collects Korean input compatibility data for various applications on Linux.  
> To contribute, run the [environment collection script](scripts/collect-env-info.sh) and submit via [Issue](../../issues).
>
> **안내:** 이 파일은 Linux 애플리케이션의 한글 입력 호환성 데이터를 수집합니다.  
> 기여하려면 [환경 수집 스크립트](scripts/collect-env-info.sh)를 실행하고 [Issue](../../issues)로 제출해주세요.

📊 **Raw Data / 원본 데이터:** [data/compatibility.md](data/compatibility.md)

---

## Rating System / 등급 시스템

| Rating | 등급 | Meaning | 의미 | Description / 설명 |
|--------|------|---------|------|-------------------|
| 🏆 **Native** | 네이티브 | Perfect | 완벽 | text-input protocol support, no config / 설정 불필요 |
| 🥇 **Gold** | 골드 | Env Vars | 환경변수 | Works with `GTK_IM_MODULE`, etc. / 환경변수로 동작 |
| 🥈 **Silver** | 실버 | XWayland | XWayland | XWayland fallback / XWayland 폴백 |
| 🥉 **Bronze** | 브론즈 | Partial | 부분 | Limited, workarounds needed / 우회 방법 필요 |

---

## Compatibility Table / 호환성 테이블

> ⚠️ **Sample Data** - The entries below are examples. Please contribute your own test results!  
> ⚠️ **견본 데이터** - 아래 항목들은 예시입니다. 여러분의 테스트 결과를 기여해주세요!

| App | Version | Type | Rating | Distro | Kernel | DE | Toolkit | IME | Notes |
|:----|:--------|:-----|:-------|:-------|:-------|:---|:--------|:----|:------|
| Firefox | 135.0.3 | GTK | 🏆 Native | openSUSE TW 20250115 | 6.12.6 | KDE Plasma 6.2.5 | GTK 3.24 | kime 3.1.1 | text-input-v3 support |
| GIMP | 3.0 | GTK | 🥇 Gold | openSUSE TW 20250115 | 6.12.6 | KDE Plasma 6.2.5 | GTK 3.24 | kime 3.1.1 | Requires GTK_IM_MODULE |
| Inkscape | 1.4 | GTK | 🥇 Gold | openSUSE TW 20250115 | 6.12.6 | KDE Plasma 6.2.5 | GTK 4.16 | kime 3.1.1 | Some feature limitations |
| Kate | 24.12.1 | Qt | 🏆 Native | openSUSE TW 20250115 | 6.12.6 | KDE Plasma 6.2.5 | Qt 6.8 | kime 3.1.1 | KDE native support |
| FreeCAD | 1.0.0 | Qt | 🥈 Silver | openSUSE TW 20250115 | 6.12.6 | KDE Plasma 6.2.5 | Qt 5.15 | kime 3.1.1 | XWayland fallback |
| LibreOffice | 24.8.4 | GTK/Qt | 🏆 Native | openSUSE TW 20250115 | 6.12.6 | KDE Plasma 6.2.5 | GTK4/Qt6 | kime 3.1.1 | Auto toolkit detection |

### Type Categories / 타입 카테고리

| Type | Description / 설명 |
|:-----|:-------------------|
| GTK | GTK-based apps / GTK 기반 앱 |
| Qt | Qt-based apps / Qt 기반 앱 |
| GTK/Qt | Multi-toolkit apps / 멀티 툴킷 앱 |
| Electron | Electron-based apps / Electron 기반 앱 |
| Flatpak | Flatpak packages / Flatpak 패키지 |
| Wine | Wine/Proton apps / Wine/Proton 앱 |
| Native | Native Wayland apps / 네이티브 Wayland 앱 |
| etc | Other / 기타 |

> Want to add a new type? Open an [Issue](../../issues)!  
> 새 타입을 추가하고 싶으시면 [Issue](../../issues)를 열어주세요!

---

## How to Contribute / 기여 방법

See **[CONTRIBUTING.md](CONTRIBUTING.md)** for detailed guidelines.  
상세한 가이드는 **[CONTRIBUTING.ko.md](CONTRIBUTING.ko.md)**를 참조하세요.

**Quick steps / 간단 절차:**
1. Run / 실행: `curl -fsSL https://raw.githubusercontent.com/kernalix7/Hangul-fixer/main/scripts/collect-env-info.sh | bash`
2. Test Korean input / 한글 입력 테스트
3. Submit [Issue](../../issues) / 제출

---

## Statistics / 통계

| Metric | 항목 | Count | 수 |
|--------|------|-------|----|
| Total Apps Tested | 테스트된 앱 | 6 | 6 |
| 🏆 Native | 네이티브 | 3 | 3 |
| 🥇 Gold | 골드 | 2 | 2 |
| 🥈 Silver | 실버 | 1 | 1 |
| 🥉 Bronze | 브론즈 | 0 | 0 |

*Last updated / 마지막 업데이트: 2025-01-23*
