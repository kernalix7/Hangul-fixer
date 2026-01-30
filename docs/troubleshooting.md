# Troubleshooting Guide / 문제 해결 가이드

> Quick solutions for common Korean input issues on Linux.  
> Linux 한글 입력 문제의 빠른 해결법.

---

## Quick Diagnosis / 빠른 진단

Run this to check your setup:  
설정을 확인하려면 이 명령을 실행하세요:

```bash
curl -fsSL https://raw.githubusercontent.com/kernalix7/Hangul-fixer/main/scripts/collect-env-info.sh | bash
```

---

## Common Issues / 자주 발생하는 문제

### 1. Korean input doesn't work at all / 한글 입력이 전혀 안 됨

**Symptoms / 증상:**
- Pressing Hangul key does nothing / 한영키를 눌러도 반응 없음
- No IME indicator visible / 입력기 표시기 안 보임

**Solutions / 해결책:**

1. **Check if IME is running / 입력기 실행 확인:**
   ```bash
   pgrep -l "kime|fcitx|ibus"
   ```
   If nothing shows, start your IME:
   ```bash
   kime &              # for kime
   fcitx5 &            # for fcitx5
   ibus-daemon -drx    # for ibus
   ```

2. **Check environment variables / 환경변수 확인:**
   ```bash
   env | grep -E "(GTK_IM|QT_IM|XMODIFIERS)"
   ```
   If empty, add to `~/.config/environment.d/ime.conf`:
   ```bash
   GTK_IM_MODULE=kime
   QT_IM_MODULE=kime
   XMODIFIERS=@im=kime
   ```
   Then log out and log back in.

---

### 2. Works in some apps, not others / 일부 앱에서만 작동

**Symptoms / 증상:**
- Firefox works, but Chrome doesn't / Firefox는 되는데 Chrome은 안 됨
- Kate works, but Electron apps don't / Kate는 되는데 Electron 앱은 안 됨

**Solutions / 해결책:**

**For Chromium/Chrome/Brave:**
```bash
# Add to .desktop file or run with:
chrome --ozone-platform=wayland
```
Or enable in `chrome://flags` → "Preferred Ozone platform" → Wayland

**For Electron apps (Discord, Slack, VSCode, etc.):**
```bash
# Add to .desktop file or run with:
discord --ozone-platform=wayland
```

**For Flatpak apps:**
```bash
flatpak override --user --talk-name=org.freedesktop.portal.*
flatpak override --user --socket=session-bus
```

---

### 3. KDE shows "Input method conflict" warning / KDE에서 "입력 방식 충돌" 경고

**Symptoms / 증상:**
- Warning popup appears / 경고 팝업 표시
- Says environment variables conflict with system settings / 환경변수와 시스템 설정 충돌

**Solutions / 해결책:**

Choose one method / 한 가지 방식만 선택:

**Option A: Use Virtual Keyboard (Recommended) / 가상 키보드 방식 (권장)**
1. Remove environment variables / 환경변수 제거:
   ```bash
   rm ~/.config/environment.d/ime.conf
   ```
2. System Settings → Input Devices → Virtual Keyboard → Select IME  
   시스템 설정 → 입력 장치 → 가상 키보드 → 입력기 선택
3. Log out and back in / 로그아웃 후 재로그인

**Option B: Keep environment variables / 환경변수 유지**
- Just ignore the warning / 경고 무시해도 됨
- Korean input still works / 한글 입력은 정상 작동

---

### 4. XWayland apps don't work / XWayland 앱에서 안 됨

**Symptoms / 증상:**
- Old apps (Java, Wine, etc.) can't input Korean / 구형 앱에서 한글 안 됨
- `xlsclients` shows the app / `xlsclients`에 앱이 표시됨

**Solutions / 해결책:**

1. **Make sure XIM daemon is running / XIM 데몬 실행 확인:**
   - kime: `kime-xim` should be running (automatic)
   - fcitx5: handles XIM internally
   - ibus: `ibus-daemon` handles XIM

2. **Check XMODIFIERS / XMODIFIERS 확인:**
   ```bash
   echo $XMODIFIERS
   # Should show: @im=kime (or fcitx, ibus)
   ```

---

### 5. Candidate window position is wrong / 후보창 위치가 이상함

**Symptoms / 증상:**
- Candidate window appears at wrong position / 후보창이 엉뚱한 곳에 표시
- Shows at top-left corner / 화면 왼쪽 상단에 표시

**Solutions / 해결책:**

This is usually an app/toolkit bug. Try:  
앱/툴킷 버그인 경우가 많음. 시도해볼 것:

1. Update to latest GTK/Qt version / 최신 GTK/Qt 버전으로 업데이트
2. Try running app in XWayland mode / XWayland 모드로 앱 실행
3. Report to app developer / 앱 개발자에게 보고

---

### 6. Wine/Proton games don't support Korean / Wine/Proton 게임에서 한글 안 됨

**Status / 상태:** ❌ Currently unsupported / 현재 미지원

**Reason / 원인:** 
Wine's Wayland driver doesn't implement IME support yet.  
Wine의 Wayland 드라이버에 IME가 구현되지 않음.

**Workaround / 우회책:**
- Use a separate text editor and copy-paste / 별도 텍스트 편집기에서 복사-붙여넣기
- Wait for Wine IME implementation / Wine IME 구현 대기

Tracking: [WineHQ Bug #29458](https://bugs.winehq.org/show_bug.cgi?id=29458)

---

### 7. Steam Deck Game Mode / Steam Deck 게임 모드

**Status / 상태:** ❌ Currently unsupported / 현재 미지원

**Reason / 원인:**
Gamescope compositor doesn't support text-input protocol.  
Gamescope 컴포지터가 text-input 프로토콜을 지원하지 않음.

**Workaround / 우회책:**
- Switch to Desktop Mode / 데스크톱 모드로 전환
- Use KDE Plasma with kime or fcitx5 / KDE Plasma에서 kime 또는 fcitx5 사용

---

## Manual Diagnostic Commands / 수동 진단 명령어

```bash
# Check session type / 세션 타입 확인
echo $XDG_SESSION_TYPE

# Check environment variables / 환경변수 확인
env | grep -E "(GTK_IM|QT_IM|XMODIFIERS)"

# Check running IME daemons / 실행 중인 입력기 확인
pgrep -la "kime|fcitx|ibus"

# Check Wayland protocol support / Wayland 프로토콜 지원 확인
weston-info 2>/dev/null | grep -i "text-input\|input-method" || \
    wayland-info 2>/dev/null | grep -i "text-input\|input-method"

# List XWayland apps / XWayland 앱 목록
xlsclients
```

---

## Still Not Working? / 여전히 안 되나요?

Please [open an Issue](../../issues/new) with:  
다음 내용으로 [Issue를 열어주세요](../../issues/new):

1. Output of the diagnostic script / 진단 스크립트 출력
2. Which app doesn't work / 안 되는 앱 이름
3. What you've tried / 시도해본 것들

---

[← Back to Main / 메인으로 돌아가기](../README.md)
