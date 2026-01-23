# Contributing to Hangul-fixer

Thank you for your interest in contributing! 🎉

## How to Contribute

### 1. Report Compatibility Data

The most valuable contribution is adding your environment/app compatibility data.

#### Using the Collection Script

```bash
curl -fsSL https://raw.githubusercontent.com/kernalix7/Hangul-fixer/main/scripts/collect-env-info.sh | bash
```

This script outputs your:
- OS, Kernel, Display Server
- Desktop Environment (DE), GTK/Qt versions
- Installed IMEs and environment variables
- Wayland protocol support

#### Submitting Data

1. Run the script and copy the output
2. Open an [Issue](../../issues) with:
   - **Title:** `[Compatibility] AppName - Rating`
   - **Body:** Script output + app information

Example:
```
App: Firefox
Version: 135.0
Rating: 🏆 Native
Notes: Works out of the box with text-input-v3

--- Environment ---
(paste script output here)
```

### 2. Test and Report App Compatibility

Test Korean input on apps and report:

| Field | Description |
|-------|-------------|
| App Name | Application name |
| Version | Specific version tested |
| Rating | 🏆 Native / 🥇 Gold / 🥈 Silver / 🥉 Bronze |
| Environment | OS, Kernel, DE |
| Notes | Any issues or workarounds |

> 📊 See [COMPATIBILITY.md](COMPATIBILITY.md) for rating definitions and full compatibility table.

### 3. Improve Documentation

- Fix typos, improve clarity
- Add missing information
- Translate content

### 4. Submit Code

- Bug fixes for scripts
- Improvements to `collect-env-info.sh`
- New utility scripts

## Pull Request Guidelines

1. Fork the repository
2. Create a branch: `git checkout -b feature/your-feature`
3. Make your changes
4. Test thoroughly
5. Commit with clear messages
6. Push and create a Pull Request

## Code Style

### Shell Scripts

- Use `set -euo pipefail` for strict mode
- Add `|| true` for commands that may fail
- Use `shellcheck` for linting
- Comment complex logic

### Markdown

- Use consistent heading levels
- Include code blocks with language hints
- Keep line length reasonable (~100 chars)

## Questions?

Open an [Issue](../../issues) with the `question` label.

---

감사합니다! 🙏
