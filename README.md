<div align="center">

# Hangul-fixer

### Linux Korean Input Guide

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)
[![Linux](https://img.shields.io/badge/Linux-FCC624?logo=linux&logoColor=black)]()

**Analysis and app-specific compatibility/solutions for Korean input issues on Linux**

[Why Broken](#-why-broken) • [Compatibility](#-compatibility) • [Input Methods](#-input-methods) • [Diagnostics](#-diagnostics) • [Contributing](#-contributing)

**English** | [한국어](README.ko.md)

</div>

---

> 📢 **We need your help!**  
> Having Korean input issues on Linux? Can't type Hangul in a specific app?  
> **Please [open an Issue](../../issues/new)!** Every report helps improve the Linux Korean input ecosystem.  
> No format required — just describe your problem, environment, and app. We'll take it from there.

---

## 🎯 Overview

Korean input on Linux varies depending on the display server, toolkit, and application type.  
The transition from X11 to Wayland has introduced many compatibility issues.

| Problem | What Hangul-fixer Provides |
|---------|---------------------------|
| Some apps work, others don't | App-specific compatibility table |
| X11 vs Wayland differences | Display server input architecture analysis |
| Hard to choose an IME | kime, fcitx5, ibus comparison |
| Not sure if my setup is correct | Automated diagnostic script |

### 🚀 Project Goals

This project aims to **standardize the Korean input environment on Linux**.

**Current Situation:**
- Korean input setup methods vary by distro, DE, and app combinations
- Difficult to identify root causes; solutions are fragmented
- Case-specific data is not systematically accumulated in the community

**What We're Doing:**
1. **Case Collection** — Accumulating compatibility data across environments (distro × DE × app × IME)
2. **Root Cause Analysis** — Identifying fundamental issues based on collected data
3. **Standardization Proposals** — Establishing recommended configurations per environment
4. **IME Improvement** — Feeding analysis results back to IME projects

### 🎯 Long-term Vision: kime

This project focuses on contributing to and improving [kime](https://github.com/Riey/kime).

- Contributing to kime's compatibility improvements using data collected from various cases
- Analyzing data from other IMEs to identify common issues
- Ultimate goal: **kime becoming the default Korean IME on multiple Linux distributions**

> 💡 **How to Contribute:** Report whether Korean input works or doesn't work in your environment.  
> Every data point helps improve the Linux Korean input ecosystem.

---

## 🔍 Why Broken

### Terminology

Understanding Linux input systems requires familiarity with related terms.

| Term | Description |
|:-----|:------------|
| **Input Method (IM)** | Software for inputting characters that require composition (Korean, Chinese, Japanese). Examples: kime, fcitx5, ibus. |
| **Input Method Framework** | Framework for IMEs to communicate with apps. ibus and fcitx5 serve as both framework and IME. |
| **XIM (X Input Method)** | Input method protocol used in X11. All X11 apps use it uniformly. |
| **text-input** | Wayland protocol for apps to inform the compositor about text input state. Versions v1, v2, v3 exist. |
| **input-method** | Wayland protocol for IMEs to communicate with the compositor. Implemented by the IME. |
| **Virtual Keyboard** | Method where the compositor (KDE, GNOME) manages the IME. Receives text-input and forwards to input-method. |
| **GTK_IM_MODULE** | Environment variable specifying which input module GTK apps should use. |
| **QT_IM_MODULE** | Environment variable specifying which input module Qt apps should use. |
| **XMODIFIERS** | Environment variable specifying XIM input method for X11/XWayland apps. Format: `@im=kime`. |

### Input Path Comparison

#### X11 Environment

| Item | Description |
|:-----|:------------|
| **Input Path** | App → XIM Protocol → IME Daemon |
| **Characteristics** | All apps use the same XIM protocol |
| **Configuration** | Single setting: `XMODIFIERS=@im=kime` |
| **Advantage** | Simple and unified structure |

#### Wayland Environment

**① Wayland Native Apps (Qt6, GTK4, etc.)**

| Item | Description |
|:-----|:------------|
| **Input Path** | App → text-input-v3 → Compositor → input-method-v2 → IME |
| **Characteristics** | Compositor mediates input method |
| **Configuration** | System Settings → Virtual Keyboard → Select IME |

**② XWayland Apps (X11 apps running on Wayland)**

| Item | Description |
|:-----|:------------|
| **Input Path** | App → XIM → XWayland → kime-xim etc. |
| **Characteristics** | **Completely separate** from Wayland input path |
| **Configuration** | `XMODIFIERS=@im=kime` environment variable required |
| **Note** | Requires separate XIM daemon (kime-xim, fcitx5, etc.) |

> **Key Point:** On Wayland, native apps and XWayland apps use **different input paths**.

### text-input Protocol Versions

| Version | Status | Features |
|:--------|:-------|:---------|
| **text-input-v1** | Deprecated | For early weston. Rarely used. |
| **text-input-v2** | In use | Mainly used by GNOME. Some feature limitations. |
| **text-input-v3** | Current standard | Used by KDE, wlroots-based compositors. Most complete feature set. |

**Problem:** Input availability depends on which version the app/toolkit supports.

### Virtual Keyboard vs Environment Variable Method

There are two ways to configure IME on Wayland.

#### 1. Virtual Keyboard Method (Recommended)

| Step | Description |
|:-----|:------------|
| 1 | Compositor (KDE/GNOME) directly manages IME |
| 2 | System Settings → Virtual Keyboard → Select IME |
| 3 | App → text-input-v3 → Compositor → input-method-v2 → IME |

**Pros:**
- Integrated with compositor, stable
- Works perfectly with Wayland native apps
- GUI management in system settings

**Cons:**
- XWayland apps need separate handling
- Limited to IMEs supported by compositor

#### 2. Environment Variable Method

```bash
# ~/.config/environment.d/ime.conf
GTK_IM_MODULE=kime
QT_IM_MODULE=kime
XMODIFIERS=@im=kime
```

**Pros:**
- Applies to all apps uniformly
- Compositor-independent

**Cons:**
- Causes "input method conflict" warning on KDE
- May bypass Wayland native path
- Unexpected behavior in some apps

### Root Causes Summary

| Cause | Description |
|:------|:------------|
| **Delayed Standardization** | `text-input` protocol standardized long after Wayland's release |
| **Protocol Fragmentation** | v1 → v2 → v3 changes led to varying support levels |
| **Dual Paths** | Wayland native and XWayland use completely different input paths |
| **Toolkit-specific Impl** | Qt, GTK, Electron each handle input differently |
| **Compositor Differences** | KDE, GNOME, wlroots support different protocol versions/methods |

### Runtime Environment Characteristics

| Environment | Description | Input Path | Korean Input |
|:------------|:------------|:-----------|:-------------|
| **Wayland Native** | Modern toolkits (Qt6, GTK4). Direct compositor communication. | text-input-v3 → compositor → IME | ✅ Works |
| **XWayland** | Compatibility layer for X11 apps on Wayland. | XIM → kime-xim etc. | ⚠️ XIM daemon needed |
| **Chromium / Chrome** | Wayland support via Ozone platform layer. Configure with `--ozone-platform=wayland` flag or in `chrome://flags`. | text-input-v3 in Wayland mode, XIM in X11 mode | ✅ Wayland mode recommended |
| **Electron** | Chromium-based app framework. Wayland/XWayland mode varies by version. | 31+ Wayland, older XWayland | ⚠️ Version dependent |
| **Gamescope** | Valve's micro compositor. Steam Deck default. Gaming optimized. | Internally uses XWayland | ❌ Unsupported |
| **Flatpak** | Sandbox blocks system IME plugin access. | Needs host IME access | ⚠️ Override needed |
| **Wine / Proton** | Own input handling. IME not implemented in Wayland driver. | Own impl (no Linux IME integration) | ❌ Unsupported |
| **Custom UI** | Blender, Unity with custom window systems. | Standard protocols not implemented | ❌ Unsupported |

> **Gamescope Note:** Gamescope is a compositor optimized for gaming performance and does not support text-input protocol.  
> For Korean input on Steam Deck, switch to Desktop Mode and use KDE Plasma.

### Environment Variables Reference

| Variable | Target | Example Values | Description |
|:---------|:-------|:---------------|:------------|
| `GTK_IM_MODULE` | GTK apps | `kime`, `fcitx`, `ibus` | Specifies GTK input module. fcitx5 uses `fcitx`. |
| `QT_IM_MODULE` | Qt apps | `kime`, `fcitx`, `ibus` | Specifies Qt input module. fcitx5 uses `fcitx`. |
| `XMODIFIERS` | X11/XWayland | `@im=kime` | Specifies XIM input method |
| `GLFW_IM_MODULE` | GLFW apps | `ibus` | For GLFW library. Used by some games. |
| `SDL_IM_MODULE` | SDL apps | `kime`, `fcitx`, `ibus` | For SDL library. Used by games, emulators. |

---

## 📊 Compatibility

See **[COMPATIBILITY.md](COMPATIBILITY.md)** for the full compatibility table.

📊 **Raw Data:** [data/compatibility.md](data/compatibility.md)

### Quick Reference

| Rating | Description |
|:-------|:------------|
| 🏆 **Native** | Works immediately without configuration |
| 🥇 **Gold** | Perfect with simple configuration |
| 🥈 **Silver** | Additional setup needed, some limitations |
| 🥉 **Bronze** | Partial support, workarounds needed |
| ❌ **Unsupported** | Does not work |

**Summary:**
- ✅ KDE/GNOME native apps: Mostly Native
- ✅ Chromium/Electron 31+: Gold with `--ozone-platform=wayland`
- ⚠️ Flatpak: Silver (portal permissions needed)
- ❌ Wine/Gamescope: Unsupported

---

## ⚙️ Input Methods

| | **kime** | **fcitx5** | **ibus** | **nimf** | **nabi** |
|:--|:---------|:-----------|:---------|:---------|:---------|
| **Features** | Lightweight, Rust-based | Multilingual, GUI config | GNOME default | Qt-based, multilingual | Korean-only |
| **Language** | Rust | C++ | C | C/C++ | C |
| **Wayland** | ✅ | ✅ | ⚠️ Limited | ❌ | ❌ |
| **XWayland** | `kime-xim` separate | Built-in support | `ibus-daemon` | XIM daemon | XIM daemon |
| **X11** | ✅ | ✅ | ✅ | ✅ | ✅ |
| **Config GUI** | ✅ (kime-indicator) | ✅ | ✅ | ✅ | ✅ |
| **Hanja Input** | ✅ | ✅ | ✅ | ✅ | ✅ |
| **Maintenance** | Active | Active | Active | Slow | Slow |
| **Recommended** | KDE, minimal | KDE, multilingual | GNOME | X11 only | X11 only |

> **Note:** nimf and nabi do not support Wayland and are only available on X11 environments.  
> For Wayland, kime or fcitx5 is recommended.

### 🖥️ IME Setup by Desktop Environment

Each desktop environment has a different way of configuring input methods.

| DE | Configuration Method | Notes |
|:---|:---------------------|:------|
| **KDE Plasma** | System Settings → Virtual Keyboard, or environment variables | Virtual Keyboard method recommended on Wayland |
| **GNOME** | `ibus` built-in, Settings → Keyboard → Input Sources | GNOME is tightly integrated with ibus |
| **Xfce / LXQt** | Environment variables required (`~/.xprofile` or `~/.pam_environment`) | X11-based, uses XIM |
| **Sway / wlroots** | Environment variables + manual daemon startup | `text-input-v3` supported |
| **Hyprland** | Environment variables + `exec-once` for daemon | wlroots-based |

**KDE Plasma 6 (Wayland) Recommended Setup:**
- System Settings → Input Devices → Virtual Keyboard → Select IME (kime, fcitx5, etc.)
- Or use environment variables and ignore KDE warnings

---

## 🔧 Diagnostics

### Environment Info Collector

To contribute to the compatibility table, you need environment information:

```bash
curl -fsSL https://raw.githubusercontent.com/kernalix7/Hangul-fixer/main/scripts/collect-env-info.sh | bash
```

This script collects:
- OS, Kernel, Display server
- Desktop environment (DE), GTK/Qt versions
- Installed IMEs and environment variables
- Wayland protocol support

### Manual Check

```bash
echo $XDG_SESSION_TYPE                      # Session type
env | grep -E "(GTK_IM|QT_IM|XMODIFIERS)"   # Environment variables
pgrep -l "kime|fcitx|ibus"                  # Daemon status
xlsclients                                   # Check XWayland apps
```

---

## 📁 Project Structure

```
Hangul-fixer/
│
├── 📄 README.md                    # English
├── 📄 README.ko.md                 # 한국어
├── 📄 COMPATIBILITY.md             # Compatibility guide & sample data
├── 📄 CONTRIBUTING.md              # Contribution guide (EN)
├── 📄 CONTRIBUTING.ko.md           # 기여 가이드 (KO)
├── 📄 LICENSE
│
├── 📊 data/
│   └── compatibility.md             # Raw compatibility data
│
└── 🔧 scripts/
    └── collect-env-info.sh         # Environment info collector
```

---

## 🤝 Contributing

See **[CONTRIBUTING.md](CONTRIBUTING.md)** for detailed contribution guidelines.

**Quick ways to contribute:**
- 📝 Report app compatibility (run `scripts/collect-env-info.sh`)
- 🔧 Share verified IME configurations
- 📚 Improve documentation
- 🐛 Report issues or corrections

Contribute via [Issue](../../issues), [Pull Request](../../pulls), or [Discussion](https://github.com/kernalix7/Hangul-fixer/discussions).

---

## 📚 References

- [Wayland text-input-v3](https://wayland.app/protocols/text-input-unstable-v3)
- [kime](https://github.com/Riey/kime)
- [fcitx5](https://fcitx-im.org/wiki/Fcitx_5)
- [Arch Wiki - Wayland](https://wiki.archlinux.org/title/Wayland)
- [Arch Wiki - Input method](https://wiki.archlinux.org/title/Input_method)

---

## 📄 License

[MIT License](LICENSE)

---

<div align="center">

⭐ **If this project helped you, please give it a Star!** ⭐

Your support helps improve the Korean input experience on Linux.

[⬆ Back to Top](#hangul-fixer)

</div>
