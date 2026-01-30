<div align="center">

# Hangul-fixer

### Linux 한글 입력 가이드

**Linux에서 한글이 안 쳐지나요? 1분 안에 해결하세요!**

[English](README.md) | **한국어**

</div>

---

## ⚡ 1분 해결

### KDE 사용자 (Ubuntu KDE, Kubuntu, openSUSE 등)

```
시스템 설정 → 입력 장치 → 가상 키보드 → kime 또는 fcitx5 선택 → 재로그인
```

### GNOME 사용자 (Ubuntu, Fedora 등)

```
설정 → 키보드 → 입력 소스 → + → 한국어 (Hangul) 추가
```

### 그 외 (Xfce, i3, Hyprland 등)

터미널에 복사-붙여넣기:
```bash
echo 'export GTK_IM_MODULE=fcitx
export QT_IM_MODULE=fcitx
export XMODIFIERS=@im=fcitx' >> ~/.profile && echo "재로그인하세요!"
```

---

## 📦 입력기가 없다면?

### fcitx5 (추천: 다국어, GUI 설정)

| 배포판 | 설치 명령 |
|:-------|:----------|
| Ubuntu/Debian | `sudo apt install fcitx5 fcitx5-hangul` |
| Fedora | `sudo dnf install fcitx5 fcitx5-hangul` |
| Arch | `sudo pacman -S fcitx5-im fcitx5-hangul` |
| openSUSE | `sudo zypper install fcitx5 fcitx5-hangul` |

### kime (추천: 가볍고 빠름, Rust 기반)

| 배포판 | 설치 방법 |
|:-------|:----------|
| Arch | `yay -S kime` 또는 [kime AUR](https://aur.archlinux.org/packages/kime) |
| openSUSE Tumbleweed | `sudo zypper install kime` |
| Fedora | `dnf copr enable toroidalfox/kime && dnf install kime` |
| Debian/Ubuntu | [GitHub Releases](https://github.com/Riey/kime/releases)에서 `.deb` 다운로드 |
| NixOS | [kime 공식 문서](https://github.com/Riey/kime) 참고 |

---

## ❓ 특정 앱에서만 안 돼요

| 앱 | 해결법 |
|:---|:-------|
| **Chrome/Brave** | 주소창에 `chrome://flags` → "Ozone" 검색 → Wayland 선택 |
| **Discord/Slack** | `--ozone-platform=wayland` 옵션으로 실행 |
| **Flatpak 앱** | `flatpak override --user --socket=session-bus` 실행 |
| **Wine 게임** | ❌ 현재 미지원 |

👉 더 자세한 해결법: **[문제 해결 가이드](docs/troubleshooting.md)**

---

## 📊 앱별 호환성

어떤 앱이 되고 안 되는지: **[COMPATIBILITY.md](COMPATIBILITY.md)**

---

## 🤝 도움 주기

한글 입력이 안 되는 앱을 발견하셨나요?  
**[Issue 열기](../../issues/new)** — 앱 이름만 적어주셔도 됩니다!

---

## 📚 더 알고 싶다면

- 📖 [왜 안 되는 걸까? (기술 심화)](docs/technical.md)
- 📖 [문제 해결 가이드](docs/troubleshooting.md)
- 📖 [기여 가이드](CONTRIBUTING.ko.md)

---

<div align="center">

⭐ **도움이 되었다면 Star!** ⭐

</div>
</div>
