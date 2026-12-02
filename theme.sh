#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

GHOSTTY_CFG="$DOTFILES_DIR/ghostty/.config/ghostty/config.ghostty"
STARSHIP_CFG="$DOTFILES_DIR/starship/.config/starship.toml"
NVIM_CFG="$DOTFILES_DIR/nvim/.config/nvim/lua/plugins/catppuccin.lua"

get_current_themes() {
  local ghostty_cur starship_cur nvim_cur
  ghostty_cur="$(sed -n -E 's/^theme[[:space:]]*=[[:space:]]*(.+)$/\1/p' "$GHOSTTY_CFG" | head -n 1)"
  starship_cur="$(sed -n -E "s/^palette[[:space:]]*=[[:space:]]*'([^']+)'.*$/\1/p" "$STARSHIP_CFG" | head -n 1)"
  nvim_cur="$(sed -n -E 's/^[[:space:]]*flavour[[:space:]]*=[[:space:]]*"([^"]+)".*$/\1/p' "$NVIM_CFG" | head -n 1)"

  echo "当前主题配置:"
  echo "  - Ghostty : ${ghostty_cur:-unknown}"
  echo "  - Starship: ${starship_cur:-unknown}"
  echo "  - Neovim  : ${nvim_cur:-unknown}"
}

replace_line() {
  local file="$1"
  local pattern="$2"
  local replacement="$3"

  if [[ ! -f "$file" ]]; then
    echo "错误: 找不到配置文件 $file" >&2
    return 1
  fi

  local tmp
  tmp="$(mktemp)"
  sed -E "s|$pattern|$replacement|" "$file" > "$tmp"
  cat "$tmp" > "$file"
  rm -f "$tmp"
}

apply_flavour() {
  local flavour="$1"
  local ghostty_theme starship_palette nvim_flavour

  case "$flavour" in
    latte)
      ghostty_theme="Catppuccin Latte"
      starship_palette="catppuccin_latte"
      nvim_flavour="latte"
      ;;
    frappe)
      ghostty_theme="Catppuccin Frappe"
      starship_palette="catppuccin_frappe"
      nvim_flavour="frappe"
      ;;
    macchiato)
      ghostty_theme="Catppuccin Macchiato"
      starship_palette="catppuccin_macchiato"
      nvim_flavour="macchiato"
      ;;
    mocha)
      ghostty_theme="Catppuccin Mocha"
      starship_palette="catppuccin_mocha"
      nvim_flavour="mocha"
      ;;
    *)
      echo "不支持的主题: $flavour（可选: latte, frappe, macchiato, mocha）" >&2
      exit 1
      ;;
  esac

  replace_line "$GHOSTTY_CFG" '^theme[[:space:]]*=.*$' "theme = $ghostty_theme"
  replace_line "$STARSHIP_CFG" '^palette[[:space:]]*=.*$' "palette = '$starship_palette'"
  replace_line "$NVIM_CFG" '^([[:space:]]*flavour[[:space:]]*=[[:space:]]*)"[^"]*"' "\\1\"$nvim_flavour\""

  echo ""
  echo "已切换为 Catppuccin $flavour:"
  echo "  - Ghostty : $ghostty_theme"
  echo "  - Starship: $starship_palette"
  echo "  - Neovim  : $nvim_flavour"
  echo ""
  echo "提示: Ghostty 可按 Cmd + Shift + , 重载配置；Starship 将在下次提示符生效；Neovim 重启后生效。"
}

main() {
  if [[ $# -gt 0 ]]; then
    apply_flavour "$1"
    exit 0
  fi

  get_current_themes
  echo ""
  echo "请选择要切换的 Catppuccin 主题:"
  echo "  1) latte     (浅色)"
  echo "  2) frappe    (中暗)"
  echo "  3) macchiato (暗色)"
  echo "  4) mocha     (深暗)"
  echo "  q) 退出"
  echo ""

  local choice
  read -r -p "输入选项 [1-4/q]: " choice
  case "$choice" in
    1|latte)     apply_flavour "latte" ;;
    2|frappe)    apply_flavour "frappe" ;;
    3|macchiato) apply_flavour "macchiato" ;;
    4|mocha)     apply_flavour "mocha" ;;
    q|Q|"")      echo "已取消。" ;;
    *)
      echo "无效选项: $choice" >&2
      exit 1
      ;;
  esac
}

main "$@"
