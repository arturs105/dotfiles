# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Homebrew over ssh support
export PATH="/opt/homebrew/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"

# Terminal.app uses a light background — tell apps to use dark-on-light colors
export COLORFGBG="0;15"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="robbyrussell"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=()

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='nvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

alias lclaude='ANTHROPIC_BASE_URL=http://localhost:11434 \
ANTHROPIC_AUTH_TOKEN=ollama \
ANTHROPIC_API_KEY="" \
claude --model gpt-oss:20b'

# Helper: determine default base branch for gwa
_gwa_default_base() {
    # 1. Check git config
    local config_base
    config_base=$(git config worktree.defaultBase 2>/dev/null)
    if [[ -n "$config_base" ]]; then
        echo "$config_base"
        return
    fi

    # 2. Auto-detect from remote HEAD
    local remote_base
    remote_base=$(git symbolic-ref refs/remotes/origin/HEAD 2>/dev/null | sed 's@^refs/remotes/origin/@@')
    if [[ -n "$remote_base" ]]; then
        echo "$remote_base"
        return
    fi

    # 3. Fall back to main
    echo "main"
}

# Git Worktree Add
# Usage: gwa <dir> [prompt] [base]
# Adds a worktree, updates submodules, and launches claude with the prompt.
# Empty/omitted prompt: no claude — just cd into the new worktree.
gwa() {
    local dir="$1"
    local prompt="$2"
    local base="${3:-$(_gwa_default_base)}"

    if git rev-parse --verify --quiet "refs/heads/$dir" >/dev/null; then
        git worktree add "$dir" "$dir" && \
        cd "$dir" && \
        git submodule update --init --recursive && \
        echo "✓ Worktree '$dir' (existing branch) ready" && \
        { [[ -z "$prompt" ]] || claude -n "$dir" "$prompt" }
    else
        git worktree add "$dir" -b "$dir" "$base" && \
        cd "$dir" && \
        git submodule update --init --recursive && \
        echo "✓ Worktree '$dir' (branch from $base) ready" && \
        { [[ -z "$prompt" ]] || claude -n "$dir" "$prompt" }
    fi
}

# Git Worktree Tmux — CLI alias for the script invoked by the tmux binding.
# See ~/.bin/gwt-tmux for the implementation.
alias gwt="$HOME/.bin/gwt-tmux"

# Git Worktree Tmux Remove — runs gwrm and closes the tmux window on success.
# Usage: gwtrm [-f]            (removes current worktree, closes current window)
#        gwtrm [-f] <branch>   (explicit; closes current window on success)
gwtrm() {
    if [[ -z "$TMUX" ]]; then
        echo "Not inside a tmux session"
        return 1
    fi
    gwrm "$@" && tmux kill-window
}

# Git Worktree Checkout
# Adds a worktree for an existing branch (local or remote)
gwc() {
    local branch="$1"
    # Default dir: use part after last slash (e.g., "andrii/pomodoro" -> "pomodoro")
    local dir="${2:-${branch##*/}}"

    if [[ -z "$branch" ]]; then
        echo "Usage: gwc <existing-branch> [directory]"
        return 1
    fi

    # Create worktree for existing branch
    git worktree add "$dir" "$branch" && \
    cd "$dir" && \
    git submodule update --init --recursive && \
    echo "✓ Worktree '$dir' (branch '$branch') ready"
}

# Git Worktree Remove
gwrm() {
    local force=""
    local branch_flag="-d"
    if [[ "$1" == "-f" ]]; then
        force="--force"
        branch_flag="-D"
        shift
    fi

    local dir="$1"

    # If no argument, use current worktree
    if [[ -z "$dir" ]]; then
        dir=$(git rev-parse --show-toplevel 2>/dev/null)
        if [[ -z "$dir" ]]; then
            echo "Not in a git repository"
            return 1
        fi

        local git_dir=$(git rev-parse --git-dir 2>/dev/null)
        if [[ "$git_dir" == ".git" ]]; then
            echo "You're in the main repository, not a worktree"
            return 1
        fi

        cd "$dir/.."
    fi

    # Get branch name before removing worktree
    local branch=$(cd "$dir" 2>/dev/null && git rev-parse --abbrev-ref HEAD 2>/dev/null)

    # Try the clean way first
    (cd "$dir" && git submodule deinit --all --force 2>/dev/null)

    if git worktree remove $force "$dir" 2>/dev/null; then
        # Also remove folder if git left it behind
        [[ -d "$dir" ]] && rm -rf "$dir"
        echo "✓ Removed worktree '$dir'"
    else
        # Nuclear option: just delete and prune
        rm -rf "$dir"
        git worktree prune
        echo "✓ Removed worktree '$dir' (forced)"
    fi

    # Delete the branch if we found one
    if [[ -n "$branch" && "$branch" != "HEAD" ]]; then
        if git branch $branch_flag "$branch" 2>/dev/null; then
            echo "✓ Deleted branch '$branch'"
        else
            echo "⚠ Could not delete branch '$branch' (may have unmerged changes, use -f)"
        fi
    fi
}

# Remote access to The Forge
#   forge              pick a tmux session with fzf (creates dev if there are none)
#   forge <name>       attach to an existing tmux session
#   forge -n <name>    create a new tmux session and attach to it
#   forge -r <old> <new>  rename a tmux session (doesn't attach)
#   forge sessions     list active tmux sessions
forge() {
    local host=arturs@the-forge.taild86a97.ts.net
    local name=dev create=0

    case "$1" in
        sessions)
            ssh "$host" "tmux list-sessions 2>/dev/null || echo 'No active sessions'"
            return
            ;;
        -r)
            if [[ -z "$2" || -z "$3" ]]; then
                echo "Usage: forge -r <old-name> <new-name>" >&2
                return 1
            fi
            if [[ "$2" == *[.:]* || "$3" == *[.:]* ]]; then
                echo "forge: session name can't contain '.' or ':'" >&2
                return 1
            fi
            # Fails if <old> doesn't exist or <new> is already taken.
            ssh "$host" "tmux rename-session -t ${(qq):-"=$2"} ${(qq)3}" \
                && echo "forge: renamed session '$2' -> '$3'"
            return
            ;;
        -n)
            if [[ -z "$2" ]]; then
                echo "Usage: forge -n <session-name>" >&2
                return 1
            fi
            name="$2" create=1
            ;;
        -*)
            echo "Usage: forge [<session> | -n <session> | -r <old> <new> | sessions]" >&2
            return 1
            ;;
        ?*)
            name="$1"
            ;;
        *)
            # No session given: pick one with fzf (falls back to dev if none exist).
            local fmt=$'#{session_name}\t#{session_windows} windows#{?session_attached,  (attached),}'
            local list
            list=$(ssh "$host" "tmux list-sessions -F ${(qq)fmt} 2>/dev/null") || list=
            if [[ -n "$list" ]]; then
                local choice
                choice=$(print -r -- "$list" | fzf --height=~40% --reverse --no-multi \
                    --delimiter=$'\t' --prompt='forge session> ' --header='↑/↓ to move, Enter to attach, Esc to cancel') \
                    || return 0
                name=${choice%%$'\t'*}
            fi
            ;;
    esac

    # tmux uses . and : as target separators, so they can't be in a session name.
    if [[ "$name" == *[.:]* ]]; then
        echo "forge: session name can't contain '.' or ':'" >&2
        return 1
    fi

    # The ~/Forge <-> Forge:~/Precious sync is set up from the client Mac only.
    # On The Forge itself it would sync ~/Forge with its own ~/Precious (a
    # loopback copy of everything), so skip it there.
    if [[ ${HOST%%.*} != the-forge ]]; then
        local sess=shuttle
        mutagen daemon start >/dev/null 2>&1
        # Recreate the sync session if it's gone.
        if ! mutagen sync list "$sess" >/dev/null 2>&1; then
            mutagen sync create --name="$sess" --sync-mode=two-way-resolved \
                "$HOME/Forge" "$host:~/Precious" >/dev/null 2>&1
        fi
        mutagen sync resume "$sess" >/dev/null 2>&1
        # `app-logs -c` empties ~/Precious, which halts the session ("one-sided root
        # emptying"). resume can't clear that halt; reset does a fresh union re-sync
        # (no deletions -> Forge archive is preserved).
        if mutagen sync list "$sess" 2>/dev/null | grep -q '^Status: Halted'; then
            mutagen sync reset "$sess" >/dev/null 2>&1
        fi
        mutagen sync flush "$sess" >/dev/null 2>&1
    fi

    # Let rcv on The Forge (yazi: press i, then drag files in) read this Mac's Desktop,
    # Documents and Downloads. macOS hides those from SSH, so a helper started here,
    # with the terminal's permissions, reads them. It only runs while connected.
    local -a fwd
    local helper=$HOME/.dotfiles/bin/rcv-helper helper_dir= helper_pid=
    if [[ ${HOST%%.*} != the-forge && -x "$helper" ]] \
        && helper_dir=$(mktemp -d "${TMPDIR:-/tmp}/forge.XXXXXX"); then
        "$helper" serve "$helper_dir/s" </dev/null >/dev/null 2>&1 &!
        helper_pid=$!
        fwd=(-R "/Users/arturs/.ssh/rcv-${helper_dir:t}.sock:$helper_dir/s")
    fi

    local q=${(qq)name} qt=${(qq):-"=$name"}   # quoted for the remote shell; = means exact match
    {
        if (( create )); then
            # Fails with "duplicate session" if the name is taken.
            ssh $fwd "$host" -t "tmux new-session -s $q"
        elif [[ "$name" == dev ]]; then
            ssh $fwd "$host" -t "tmux new-session -A -s dev"
        else
            # Attach only: a typo shouldn't silently spawn a new session.
            ssh $fwd "$host" -t "tmux attach-session -t $qt" \
                || echo "forge: no session '$name' (create it with: forge -n $name; list with: forge sessions)" >&2
        fi
    } always {
        [[ -n "$helper_pid" ]] && kill "$helper_pid" 2>/dev/null
        [[ -n "$helper_dir" ]] && rm -f -- "$helper_dir/s" && rmdir -- "$helper_dir"
    }
}

# PolyMic shortcuts
alias dr='./scripts/device-run.sh'
alias al='./scripts/app-logs.sh'
alias oi='./scripts/ota-install.sh'
alias ox='./scripts/open-xcode-locally.sh'
alias opl='./scripts/open-project-locally.sh'
PM_REPO="$HOME/Projects/multi-mic.git"
unalias pm 2>/dev/null                 # drop the old alias so re-sourcing can redefine pm as a function
pm() { cd "$PM_REPO${1:+/$1}"; }       # `pm` → repo root, `pm <worktree>` → that worktree
_pm() {                                # complete worktree dir names from `git worktree list`
    local -a worktrees
    worktrees=(${(f)"$(git -C "$PM_REPO" worktree list --porcelain 2>/dev/null | awk '/^worktree /{print substr($0,10)}')"})
    worktrees=(${worktrees#$PM_REPO/})   # make paths relative to the repo root
    worktrees=(${worktrees:#$PM_REPO})   # drop the bare root entry
    compadd -a worktrees
}
compdef _pm pm
alias qr='./scripts/qrgen.sh'

# Mac Mini <-> MacBook integration
grab() { printf "\033]52;c;%s\a" "$(base64 < "${1:--}" | tr -d '\n')"; }

# Common shortcuts
alias ls='ls -F'
alias ll='ls -l'
alias l='ls'
alias lal='ls -al'
alias c='clear'
alias u='cd ..' #Up

#Git aliases
alias g='git'
alias gs='git status'
alias gb='git branch'
alias gc='git commit'
alias gch='git checkout'
alias gl='git log'
alias ga='git add'
alias gss='git stash save'
alias gsl='git stash list'
alias gsp='git stash pop'
alias gps='git push'
alias gpl='git pull'
alias grs='git restore --staged'

alias gwl='git worktree list'
alias gwp='git worktree prune'

#Back
alias b='cd -'

#Work
alias reset-xcode='rm -rf ~/Library/Developer/Xcode/DerivedData'
alias list-sims="xcrun simctl list devices available"

#Final Cut Pro
alias reset-fcpx='rm ~/Library/Application\ Support/.ffuserdata'

# Logic Pro
alias reset-lpx='rm ~/Library/Application\ Support/.lpxuserdata' 
