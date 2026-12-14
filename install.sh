#!/usr/bin/env bash
set -euo pipefail

# Directory where dotfiles repo lives
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="${HOME}"
BACKUP_DIR="${HOME}/.dotfiles_backup/$(date +%Y%m%d_%H%M%S)"

# List of available packages
ALL_PACKAGES=(
    claude
    dunst
    fish
    fontconfig
    foot
    gtk
    librewolf
    nvim
    pi
    rofi
    scripts
    sway
    swaylock
    waybar
)

# Print helper
info() { echo -e "\033[1;34m[INFO]\033[0m $*"; }
warn() { echo -e "\033[1;33m[WARN]\033[0m $*"; }
error() { echo -e "\033[1;31m[ERROR]\033[0m $*" >&2; }
success() { echo -e "\033[1;32m[OK]\033[0m $*"; }

# Check for GNU Stow
check_stow() {
    if ! command -v stow >/dev/null 2>&1; then
        error "GNU Stow is not installed."
        echo "Install it using: sudo pacman -S stow"
        exit 1
    fi
}

# Scan for conflicting files/symlinks and back them up safely
backup_conflicts() {
    local pkg="$1"
    local backed_up=0

    # Find relative file and symlink paths in package
    while IFS= read -r rel_file; do
        local dest_file="${TARGET_DIR}/${rel_file}"
        if [[ -e "$dest_file" || -L "$dest_file" ]]; then
            # If already pointing to the repository version, no conflict
            local current_target
            current_target="$(readlink -f "$dest_file" 2>/dev/null || true)"
            local repo_target
            repo_target="$(readlink -f "$DOTFILES_DIR/$pkg/$rel_file" 2>/dev/null || true)"

            if [[ -n "$current_target" && "$current_target" == "$repo_target" ]]; then
                continue
            fi

            if [[ $backed_up -eq 0 ]]; then
                mkdir -p "$BACKUP_DIR"
                backed_up=1
            fi
            local dest_dir
            dest_dir="$(dirname "$rel_file")"
            mkdir -p "${BACKUP_DIR}/${dest_dir}"
            warn "Backing up existing: $dest_file -> ${BACKUP_DIR}/${rel_file}"
            mv "$dest_file" "${BACKUP_DIR}/${rel_file}"
        fi
    done < <(cd "$DOTFILES_DIR/$pkg" && find . -mindepth 1 \( -type f -o -type l \) -printf "%P\n")
}

# Point the default LibreWolf profile at the stowed theme. The profile
# folder name is random per machine, so stow can't target it directly.
link_librewolf_profile() {
    local base="${TARGET_DIR}/.config/librewolf/librewolf"
    local prof
    prof="$(sed -n 's/^Default=\(.*\.default-release\)$/\1/p' \
        "$base/profiles.ini" 2>/dev/null | head -n 1)"
    if [[ -z "$prof" || ! -d "$base/$prof" ]]; then
        warn "No LibreWolf profile found; start LibreWolf once, then rerun."
        return
    fi
    local f
    for f in chrome user.js; do
        if [[ -L "$base/$prof/$f" ]]; then
            continue
        fi
        if [[ -e "$base/$prof/$f" ]]; then
            mkdir -p "$BACKUP_DIR"
            warn "Backing up existing: $base/$prof/$f"
            mv "$base/$prof/$f" "$BACKUP_DIR/librewolf-$f"
        fi
        ln -s "../../theme/$f" "$base/$prof/$f"
        info "Linked LibreWolf profile $f"
    done
}

# Main installation
main() {
    local dry_run=0
    local target_packages=()

    for arg in "$@"; do
        case "$arg" in
            --dry-run|-n)
                dry_run=1
                ;;
            --help|-h)
                echo "Usage: ./install.sh [--dry-run|-n] [package1 package2 ...]"
                echo "Available packages: ${ALL_PACKAGES[*]}"
                exit 0
                ;;
            *)
                target_packages+=("$arg")
                ;;
        esac
    done

    check_stow

    if [[ ${#target_packages[@]} -eq 0 ]]; then
        target_packages=("${ALL_PACKAGES[@]}")
    fi

    info "Starting dotfiles setup with GNU Stow..."
    info "Source: $DOTFILES_DIR"
    info "Target: $TARGET_DIR"

    for pkg in "${target_packages[@]}"; do
        if [[ ! -d "$DOTFILES_DIR/$pkg" ]]; then
            warn "Package '$pkg' does not exist in repository. Skipping."
            continue
        fi

        info "Processing package: $pkg"

        if [[ $dry_run -eq 0 ]]; then
            backup_conflicts "$pkg"
            # A real ~/.claude keeps stow from linking the whole folder,
            # which would put chat history inside this public repo.
            if [[ "$pkg" == claude ]]; then
                mkdir -p "$TARGET_DIR/.claude"
            fi
            stow -v -R -d "$DOTFILES_DIR" -t "$TARGET_DIR" "$pkg"
            if [[ "$pkg" == librewolf ]]; then
                link_librewolf_profile
            fi
            local link_skills="$TARGET_DIR/Projects/agent-skills"
            link_skills+="/scripts/link-claude.sh"
            if [[ "$pkg" == claude && -x "$link_skills" ]]; then
                info "Linking agent-skills into ~/.claude/skills..."
                "$link_skills"
            fi
        else
            stow -n -v -R -d "$DOTFILES_DIR" -t "$TARGET_DIR" "$pkg"
        fi
    done

    if [[ -d "$BACKUP_DIR" ]]; then
        info "Conflicting files were backed up safely to: $BACKUP_DIR"
    fi

    success "Dotfiles installation complete!"
}

main "$@"
