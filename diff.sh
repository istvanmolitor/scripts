#!/bin/sh
set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

YELLOW='\033[1;33m'
CYAN='\033[0;36m'
RESET='\033[0m'

has_changes=false

show_package_diff() {
  dir="$1"
  name="$2"

  [ -d "$dir/.git" ] || return

  untracked="$(git -C "$dir" ls-files --others --exclude-standard)"

  if git -C "$dir" diff --quiet && \
     git -C "$dir" diff --cached --quiet && \
     [ -z "$untracked" ]; then
    return
  fi

  has_changes=true

  printf "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}\n"
  printf "${CYAN}📦 $name${RESET} ($dir)\n"
  printf "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}\n"

  git -C "$dir" --no-pager diff
  git -C "$dir" --no-pager diff --cached

  if [ -n "$untracked" ]; then
    printf "\n${YELLOW}Nem verziókezelt fájlok:${RESET}\n"
    echo "$untracked"
  fi

  echo ""
}

for base in "$PROJECT_ROOT/packages" "$PROJECT_ROOT/resources/js/packages"; do
  [ -d "$base" ] || continue

  for pkg in "$base"/*/; do
    [ -d "$pkg" ] || continue
    show_package_diff "$pkg" "$(basename "$pkg")"
  done
done

if [ "$has_changes" = false ]; then
  printf "${YELLOW}✓ Nincs változás egyik csomagban sem${RESET}\n"
fi
