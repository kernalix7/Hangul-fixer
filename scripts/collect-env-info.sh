#!/bin/bash
#
# Hangul-fixer Environment Info Collector
# 호환성 목록 기여를 위한 시스템 환경 정보 수집 스크립트
#
# Usage: ./collect-env-info.sh
#

set -euo pipefail

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

print_header() {
    echo -e "\n${CYAN}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}  $1${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════${NC}"
}

print_item() {
    printf "${GREEN}%-20s${NC} %s\n" "$1:" "$2"
}

# ============================================================================
# System Information
# ============================================================================

get_os_info() {
    if [ -f /etc/os-release ]; then
        grep -oP '^PRETTY_NAME="\K[^"]+' /etc/os-release 2>/dev/null ||
        grep -oP '^NAME="\K[^"]+' /etc/os-release 2>/dev/null ||
        echo "Unknown"
    else
        echo "Unknown"
    fi
}

get_kernel_version() {
    uname -r | cut -d'-' -f1
}

get_display_server() {
    if [ -n "${WAYLAND_DISPLAY:-}" ]; then
        echo "Wayland"
    elif [ -n "${DISPLAY:-}" ]; then
        echo "X11"
    else
        echo "Unknown"
    fi
}

get_session_type() {
    echo "${XDG_SESSION_TYPE:-unknown}"
}

# ============================================================================
# Desktop Environment
# ============================================================================

get_de_info() {
    echo "${XDG_CURRENT_DESKTOP:-${DESKTOP_SESSION:-unknown}}"
}

get_de_version() {
    local ver=""
    
    ver=$(plasmashell --version 2>/dev/null | grep -oP '\d+\.\d+\.\d+' || true)
    if [ -n "$ver" ]; then echo "$ver"; return 0; fi
    
    ver=$(gnome-shell --version 2>/dev/null | grep -oP '\d+\.\d+' || true)
    if [ -n "$ver" ]; then echo "$ver"; return 0; fi
    
    ver=$(xfce4-session --version 2>/dev/null | head -1 | grep -oP '\d+\.\d+' || true)
    if [ -n "$ver" ]; then echo "$ver"; return 0; fi
    
    ver=$(sway --version 2>/dev/null | grep -oP '\d+\.\d+\.\d+' || true)
    if [ -n "$ver" ]; then echo "$ver"; return 0; fi
    
    ver=$(hyprctl version 2>/dev/null | grep -oP 'v\d+\.\d+\.\d+' || true)
    if [ -n "$ver" ]; then echo "$ver"; return 0; fi
    
    echo ""
    return 0
}

# ============================================================================
# Toolkit Versions
# ============================================================================

get_gtk_version() {
    local gtk4=""
    gtk4=$(pkg-config --modversion gtk4 2>/dev/null || true)
    if [ -n "$gtk4" ]; then
        echo "GTK ${gtk4}"
        return 0
    fi
    
    local gtk3=""
    gtk3=$(pkg-config --modversion gtk+-3.0 2>/dev/null || true)
    if [ -n "$gtk3" ]; then
        echo "GTK ${gtk3}"
        return 0
    fi
    
    echo "Unknown"
    return 0
}

get_qt_version() {
    local qt6=""
    qt6=$(qmake6 --version 2>/dev/null | grep -oP 'Qt version \K\d+\.\d+\.\d+' || true)
    if [ -n "$qt6" ]; then
        echo "Qt ${qt6}"
        return 0
    fi
    
    local qt5=""
    qt5=$(qmake --version 2>/dev/null | grep -oP 'Qt version \K\d+\.\d+\.\d+' || true)
    if [ -n "$qt5" ]; then
        echo "Qt ${qt5}"
        return 0
    fi
    
    echo "Unknown"
    return 0
}

# ============================================================================
# IME Information
# ============================================================================

# Known IME binaries
IME_BINARIES=(kime fcitx5 ibus nimf nabi)

get_ime_info() {
    local found=0
    for ime in "${IME_BINARIES[@]}"; do
        if command -v "$ime" &>/dev/null; then
            local ver=""
            ver=$($ime --version 2>/dev/null | grep -oP '\d+\.\d+\.\d+' | head -1 || true)
            echo "$ime${ver:+ $ver}"
            found=1
        fi
    done
    [ "$found" -eq 0 ] && echo "None detected"
    return 0
}

get_active_ime() {
    local im="${GTK_IM_MODULE:-${QT_IM_MODULE:-}}"
    if [ -n "$im" ]; then
        echo "$im"
        return 0
    fi
    
    local xmod="${XMODIFIERS:-}"
    if [[ "$xmod" == *"@im="* ]]; then
        echo "$xmod" | grep -oP '@im=\K\w+' || true
        return 0
    fi
    
    echo "Not configured"
    return 0
}

# ============================================================================
# Wayland Protocol Support Detection
# ============================================================================

get_wayland_protocols() {
    if [ -z "${WAYLAND_DISPLAY:-}" ]; then
        echo "Not running on Wayland"
        return 0
    fi
    
    # Try wayland-info first
    if command -v wayland-info &>/dev/null; then
        wayland-info 2>/dev/null | grep -i "interface:" | head -20 || true
        return 0
    fi
    
    # Fallback: detect from compositor process
    if pgrep -x "kwin_wayland" &>/dev/null; then
        echo "KDE KWin - supports: text-input-v2, text-input-v3, input-method-v2"
    elif pgrep -x "gnome-shell" &>/dev/null; then
        echo "GNOME Shell - supports: text-input-v3"
    elif pgrep -x "sway" &>/dev/null; then
        echo "Sway - supports: text-input-v3, input-method-v2"
    else
        echo "Unknown compositor - install wayland-info for details"
    fi
    return 0
}

# ============================================================================
# Environment Variables Check
# ============================================================================

check_ime_env_vars() {
    echo ""
    print_item "GTK_IM_MODULE" "${GTK_IM_MODULE:-not set}"
    print_item "QT_IM_MODULE" "${QT_IM_MODULE:-not set}"
    print_item "XMODIFIERS" "${XMODIFIERS:-not set}"
    print_item "SDL_IM_MODULE" "${SDL_IM_MODULE:-not set}"
    print_item "GLFW_IM_MODULE" "${GLFW_IM_MODULE:-not set}"
    print_item "INPUT_METHOD" "${INPUT_METHOD:-not set}"
    
    # Wayland-specific
    if [ -n "${WAYLAND_DISPLAY:-}" ]; then
        echo ""
        print_item "WAYLAND_DISPLAY" "${WAYLAND_DISPLAY}"
        print_item "XDG_SESSION_TYPE" "${XDG_SESSION_TYPE:-not set}"
    fi
}

# ============================================================================
# Main Output
# ============================================================================

main() {
    echo -e "${BLUE}"
    echo "╔═══════════════════════════════════════════════════════════════╗"
    echo "║     Hangul-fixer Environment Info Collector                   ║"
    echo "║     한글 입력기 호환성 정보 수집기                                  ║"
    echo "╚═══════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    
    # System Info
    print_header "System Information"
    print_item "OS" "$(get_os_info)"
    print_item "Kernel" "$(get_kernel_version)"
    print_item "Display Server" "$(get_display_server)"
    print_item "Session Type" "$(get_session_type)"
    
    # Desktop Environment
    print_header "Desktop Environment"
    print_item "DE" "$(get_de_info)"
    print_item "DE Version" "$(get_de_version)"
    print_item "GTK" "$(get_gtk_version)"
    print_item "Qt" "$(get_qt_version)"
    
    # IME Info
    print_header "Input Method (IME)"
    print_item "Active IME" "$(get_active_ime)"
    echo ""
    echo "Installed IMEs:"
    get_ime_info | while read -r ime; do
        echo "  • $ime"
    done
    
    # Environment Variables
    print_header "IME Environment Variables"
    check_ime_env_vars
    
    # Wayland Protocols (if applicable)
    if [ -n "${WAYLAND_DISPLAY:-}" ]; then
        print_header "Wayland Protocol Support"
        get_wayland_protocols
    fi
    
    # Summary for copy-paste
    print_header "📋 Summary (for compatibility table)"
    echo ""
    echo -e "${YELLOW}| App | Version | Rating | $(get_os_info) | $(get_kernel_version) | $(get_de_info) $(get_de_version) | ... | ... | ... |${NC}"
    echo ""
}

# Run main
main
