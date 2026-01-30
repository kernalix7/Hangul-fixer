<div align="center">

# Hangul-fixer

### Linux Korean Input Guide

**Korean not working on Linux? Fix it in 1 minute!**

**English** | [한국어](README.ko.md)

</div>

---

## ⚡ 1-Minute Fix

### KDE Users (Kubuntu, openSUSE, etc.)

```
System Settings → Input Devices → Virtual Keyboard → Select kime or fcitx5 → Re-login
```

### GNOME Users (Ubuntu, Fedora, etc.)

```
Settings → Keyboard → Input Sources → + → Korean (Hangul)
```

### Others (Xfce, i3, Hyprland, etc.)

Copy-paste into terminal:
```bash
echo 'export GTK_IM_MODULE=fcitx
export QT_IM_MODULE=fcitx
export XMODIFIERS=@im=fcitx' >> ~/.profile && echo "Please re-login!"
```

---

## 📦 No IME installed?

### fcitx5 (Recommended: Multi-language, GUI config)

| Distro | Install Command |
|:-------|:----------------|
| Ubuntu/Debian | `sudo apt install fcitx5 fcitx5-hangul` |
| Fedora | `sudo dnf install fcitx5 fcitx5-hangul` |
| Arch | `sudo pacman -S fcitx5-im fcitx5-hangul` |
| openSUSE | `sudo zypper install fcitx5 fcitx5-hangul` |

### kime (Recommended: Lightweight, Rust-based)

| Distro | Install Method |
|:-------|:---------------|
| Arch | `yay -S kime` or [kime AUR](https://aur.archlinux.org/packages/kime) |
| openSUSE Tumbleweed | `sudo zypper install kime` |
| Fedora | `dnf copr enable toroidalfox/kime && dnf install kime` |
| Debian/Ubuntu | Download `.deb` from [GitHub Releases](https://github.com/Riey/kime/releases) |
| NixOS | See [kime official docs](https://github.com/Riey/kime) |

---

## ❓ Only some apps don't work?

| App | Fix |
|:----|:----|
| **Chrome/Brave** | Go to `chrome://flags` → Search "Ozone" → Select Wayland |
| **Discord/Slack** | Launch with `--ozone-platform=wayland` |
| **Flatpak apps** | Run `flatpak override --user --socket=session-bus` |
| **Wine games** | ❌ Currently unsupported |

👉 More solutions: **[Troubleshooting Guide](docs/troubleshooting.md)**

---

## 📊 App Compatibility

Which apps work? **[COMPATIBILITY.md](COMPATIBILITY.md)**

---

## 🤝 Help Us

Found an app that doesn't work?  
**[Open an Issue](../../issues/new)** — Just tell us the app name!

---

## 📚 Learn More

- 📖 [Why doesn't it work? (Technical)](docs/technical.md)
- 📖 [Troubleshooting Guide](docs/troubleshooting.md)
- 📖 [Contributing Guide](CONTRIBUTING.md)

---

<div align="center">

⭐ **Helped you? Give it a Star!** ⭐

</div>

