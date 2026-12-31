#!/usr/bin/env bash
#
# Idempotent — safe to run multiple times.
# Existing non-symlink files are backed up with a timestamped suffix.

set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

link() {
    local src="$1"
    local dest="$2"

    if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then
        echo "✓ $dest (already linked)"
        return
    fi

    if [[ -e "$dest" || -L "$dest" ]]; then
        local backup="$dest.backup-$(date +%Y%m%d-%H%M%S)"
        mv "$dest" "$backup"
        echo "  backed up existing $dest -> $backup"
    fi

    mkdir -p "$(dirname "$dest")"
    ln -s "$src" "$dest"
    echo "✓ $dest -> $src"
}

echo "Linking from $DOTFILES"
echo ""

# Shell
link "$DOTFILES/zshrc"    "$HOME/.zshrc"
link "$DOTFILES/zprofile" "$HOME/.zprofile"

# Git
# ~/.gitconfig must be a real file, not a symlink: actions/checkout on the
# self-hosted runners copies a symlinked ~/.gitconfig as a symlink into its
# temp HOME, so its "temporary" global config (CI token, safe.directory)
# is written straight into this repo's gitconfig and breaks `git push`.
if [[ -L "$HOME/.gitconfig" ]]; then
    rm "$HOME/.gitconfig"
fi
if ! grep -qsF "path = $DOTFILES/gitconfig" "$HOME/.gitconfig"; then
    printf '[include]\n\tpath = %s\n' "$DOTFILES/gitconfig" >> "$HOME/.gitconfig"
    echo "✓ $HOME/.gitconfig includes $DOTFILES/gitconfig"
else
    echo "✓ $HOME/.gitconfig (already includes $DOTFILES/gitconfig)"
fi

# Vim
link "$DOTFILES/vimrc" "$HOME/.vimrc"
link "$DOTFILES/vim"   "$HOME/.vim"

# Tmux
link "$DOTFILES/tmux.conf" "$HOME/.tmux.conf"

# Tmux helper scripts (referenced by bindings in tmux.conf)
mkdir -p "$HOME/.bin"
link "$DOTFILES/bin/gwt-tmux"      "$HOME/.bin/gwt-tmux"
link "$DOTFILES/bin/gwt-tmux-pick" "$HOME/.bin/gwt-tmux-pick"
link "$DOTFILES/bin/gwtrm-tmux"    "$HOME/.bin/gwtrm-tmux"

# Command-line tools (~/.local/bin is on PATH)
mkdir -p "$HOME/.local/bin"
link "$DOTFILES/bin/snd" "$HOME/.local/bin/snd"
link "$DOTFILES/bin/rcv" "$HOME/.local/bin/rcv"

# Yazi (linked one by one: ~/.config/yazi also holds plugins installed by `ya pkg`)
link "$DOTFILES/yazi/keymap.toml"        "$HOME/.config/yazi/keymap.toml"
link "$DOTFILES/yazi/plugins/snd.yazi"   "$HOME/.config/yazi/plugins/snd.yazi"

# Claude Code
mkdir -p "$HOME/.claude"
link "$DOTFILES/claude/settings.json" "$HOME/.claude/settings.json"
link "$DOTFILES/claude/CLAUDE.md"     "$HOME/.claude/CLAUDE.md"
link "$DOTFILES/claude/agents"        "$HOME/.claude/agents"
link "$DOTFILES/claude/hooks"         "$HOME/.claude/hooks"
link "$DOTFILES/claude/skills"        "$HOME/.claude/skills"

echo ""
echo "Done."
echo ""
echo "Next steps (if not already set up on this machine):"
echo "  1. Install Homebrew:  https://brew.sh"
echo "  2. Install Oh My Zsh: https://ohmyz.sh"
echo "     (run BEFORE opening a new shell — OMZ's installer overwrites ~/.zshrc,"
echo "      but this script already linked yours, so you'll be prompted)"
echo "  3. Create ~/.secrets with any API keys (see zprofile for the loader)"
echo "  4. Open a new terminal tab to pick up the new config"
