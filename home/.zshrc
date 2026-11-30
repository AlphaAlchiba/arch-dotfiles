# ~/.zshrc - Modern Zsh Configuration

# --- 1. Completions & Menu ---
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*:*:*:*:descriptions' format '%F{blue}-- %d --%f'
zstyle ':completion:*:messages' format ' %F{purple} -- %d --%f'
zstyle ':completion:*:warnings' format ' %F{red} -- no matches found --%f'
zstyle ':completion:*' group-name '' # Group results by type

autoload -Uz add-zsh-hook

# Optimized compinit (only runs once a day or if changed)
if [[ -n ${ZDOTDIR:-$HOME}/.zcompdump(#qN.m-1) ]]; then
  autoload -Uz compinit && compinit -C
else
  autoload -Uz compinit && compinit
fi

# --- 2. History & Prefix Search ---
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE

# Robust Prefix Search (Try different escape sequences)
autoload -U up-line-or-beginning-search
autoload -U down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search

# Bind for both "Normal" and "Application" cursor modes
bindkey "^[[A" up-line-or-beginning-search
bindkey "^[OA" up-line-or-beginning-search
bindkey "^[[B" down-line-or-beginning-search
bindkey "^[OB" down-line-or-beginning-search

# Ctrl+Backspace: delete previous word (matches Kitty CSI-u sequence)
bindkey '^[[127;5u' backward-kill-word

# Ctrl+arrows / Ctrl+Delete: Kitty sends legacy xterm sequences (no CSI-u unless
# the app requests it), which zsh has no default binding for. Without these the
# trailing letter leaks into the buffer (Ctrl+Left types "D", Ctrl+Right "C").
bindkey '^[[1;5D' backward-word
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5A' beginning-of-line
bindkey '^[[1;5B' end-of-line
bindkey '^[[3;5~' kill-word

# --- 3. Navigation Pro-Tips ---
# Global Aliases (type ... and it becomes ../..)
alias -g ...='../..'
alias -g ....='../../..'
alias -g .....='../../../..'
alias -g G='| grep'
alias -g L='| less'
alias -g H='| head'
alias -g T='| tail'
alias -g W='| wc -l'
alias -g J='| jq'
alias -g c='clear'
alias -g cl='clear'

# Directory Stack (type "d" to see last 10 dirs, then "1-9" to jump)
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS
setopt PUSHD_MINUS
alias d='dirs -v | head -n 10'
alias 1='cd -1'
alias 2='cd -2'
alias 3='cd -3'
alias 4='cd -4'

# cd + ls: change directory, then list it. A function (not an alias) so the
# target directory is forwarded to cd. Aborts on a failed cd so we never list
# the directory we just failed to leave.
cs() {
  cd -- "$@" || return
  ls
}

# --- 4. Aliases (Modern Tools) ---

# Tree command ignore pattern
TREE_IGNORE=".git|node_modules|__pycache__|.venv|venv|.tox|.nox|.mypy_cache|.pytest_cache|.ruff_cache|.hypothesis|.coverage|htmlcov|*.pyc|*.egg-info|.pdm-python|.Python|target|build|dist|.next|.nuxt|.svelte-kit|.output|.vercel|.serverless|.eslintcache|.cache|.pnpm-store|package-lock.json|yarn.lock|pnpm-lock.yaml|bun.lockb|.terraform|*.tfstate*|crash.log|crash.*.log|.terraform.lock.hcl|.gradle|.idea|.vscode|.vs|vendor|.bundle|.DS_Store|Thumbs.db|*.swp|*.swo|*~|.env|.env.*|*.log|coverage|.nyc_output|go.sum|npm-debug.log*"

# Dynamic tree aliases: t[N][d][s][p] where:
#   N = depth (2-5, omit for unlimited)
#   d = directories only
#   s = show size (-h -s --du)
#   p = show permissions (-p)
# Always shows hidden files (-a) with color (-C) and ignores TREE_IGNORE
__tree() {
  local name=$1; shift
  local -a a=()
  local rest=${name#t}
  if [[ $rest =~ ^([^0-9]*)([0-9])(.*)$ ]]; then
    a+=(-L "$match[2]")
    rest="${match[1]}${match[3]}"
  fi
  [[ $rest == *d* ]] && a+=(-d)
  [[ $rest == *s* ]] && a+=(-h -s --du)
  [[ $rest == *p* ]] && a+=(-p)
  command tree "${a[@]}" -a -C -I "$TREE_IGNORE" "$@"
}
for _depth in "" 2 3 4 5; do
  alias "t$_depth=__tree t$_depth"
  for _f1 in d s p; do
    alias "t${_depth}$_f1=__tree t${_depth}$_f1"
    for _f2 in d s p; do
      [[ $_f1 == $_f2 ]] && continue
      alias "t${_depth}$_f1$_f2=__tree t${_depth}$_f1$_f2"
      for _f3 in d s p; do
        [[ $_f2 == $_f3 || $_f1 == $_f3 ]] && continue
        alias "t${_depth}$_f1$_f2$_f3=__tree t${_depth}$_f1$_f2$_f3"
      done
    done
  done
done
# Number-at-end variants (e.g. tdsp2, ts3, etc.)
for _depth in 2 3 4 5; do
  for _f1 in d s p; do
    alias "t$_f1$_depth=__tree t$_f1$_depth"
    for _f2 in d s p; do
      [[ $_f1 == $_f2 ]] && continue
      alias "t$_f1$_f2$_depth=__tree t$_f1$_f2$_depth"
      for _f3 in d s p; do
        [[ $_f2 == $_f3 || $_f1 == $_f3 ]] && continue
        alias "t$_f1$_f2$_f3$_depth=__tree t$_f1$_f2$_f3$_depth"
      done
    done
  done
done
unset _depth _f1 _f2 _f3
	
alias ls='eza --icons --group-directories-first'
alias ll='eza -lh --icons --group-directories-first --header --git'
alias la='eza -a --icons --group-directories-first'
alias lt='eza --tree --level=2 --icons'
alias cat='bat --paging=never'
alias tldrl='tldr -l | fzf --preview "tldr {1} --color=always" --preview-window=right,70% | xargs tldr'

# Remove line numbers from code snippets (detects 5-6 char gutters)
# Automatically copies the result back to the clipboard
sn() {
  if [[ -t 0 && $# -eq 0 ]]; then
    # Read from clipboard, strip, copy back, and print
    wl-paste | sed -E 's/^[[:space:]]*[0-9]+[[:space:]]?//' | tee >(pbcopy)
  else
    # Read from pipe/file, strip, copy to clipboard, and print
    sed -E 's/^[[:space:]]*[0-9]+[[:space:]]?//' "$@" | tee >(pbcopy)
  fi
}

# Safe Aliases
alias cp='cp -i'
alias mv='mv -i'
alias mkdir='mkdir -p'
alias df='df -h'

# Double-tap ESC to prepend sudo
sudo-command-line() {
    [[ -z $BUFFER ]] && zle up-history
    if [[ $BUFFER == sudo\ * ]]; then
        LBUFFER="${LBUFFER#sudo }"
    else
        LBUFFER="sudo $LBUFFER"
    fi
}
zle -N sudo-command-line
bindkey "\e\e" sudo-command-line
alias lg='lazygit'
alias grep='grep --color=auto'
alias g='gemini'
alias oc='opencode'
# Reload this file in the current shell (picks up edits without a new terminal)
alias reload='source ~/.zshrc'
alias r='source ~/.zshrc'

# --- 4e. Quick Ask (opencode) ---
# `?? <question>` asks opencode and renders the answer as markdown.
#   - Keeps a session id in ~/.cache/opencode-ask/session so follow-up
#     questions remember earlier turns. `?? --new` starts a fresh session.
#   - Uses the flash model with the build agent: the plan agent adds ~3s of
#     planning overhead that a one-shot question does not need.
#   - glow renders the markdown; it is a single binary, unlike the old
#     uvx+python+rich pipeline.
_ask() {
  local cache="${XDG_CACHE_HOME:-$HOME/.cache}/opencode-ask"
  local sid_file="$cache/session"
  local model="opencode-go/deepseek-v4.1-flash"
  local sid=""

  mkdir -p "$cache"

  if [[ "$1" == "--new" ]]; then
    shift
    rm -f "$sid_file"
  elif [[ -f "$sid_file" ]]; then
    sid=$(<"$sid_file")
  fi

  if [[ $# -eq 0 ]]; then
    print -u2 "usage: ?? <question>   (?? --new <question> to reset memory)"
    return 1
  fi

  # Ask for a short but complete answer; the model otherwise rambles.
  # The formatting hint matters: a wall of plain text is hard to scan in a
  # terminal, so ask for light markdown structure without turning it into a
  # heading-heavy document.
  local prompt="Answer this concisely but completely. Use light markdown formatting so it is easy to scan in a terminal: short paragraphs or bullets, and bold for key terms. Keep it subtle — no big headings, no tables, no horizontal rules. No preamble, no restating the question. Question: $*"

  local -a args=(run --agent build --model "$model" --format json)
  [[ -n "$sid" ]] && args+=(--session "$sid")

  local out
  out=$(opencode "${args[@]}" "$prompt" 2>&1) || {
    print -u2 "opencode failed:"
    print -u2 -- "$out"
    return 1
  }

  # Remember the session so the next call continues this conversation.
  local new_sid
  new_sid=$(print -r -- "$out" | jq -r 'select(.sessionID) | .sessionID' 2>/dev/null | head -1)
  [[ -n "$new_sid" ]] && print -r -- "$new_sid" >"$sid_file"

  local text
  text=$(print -r -- "$out" | jq -r 'select(.type=="text") | .part.text' 2>/dev/null)
  if [[ -z "$text" ]]; then
    print -u2 "no answer returned"
    return 1
  fi

  # glow must do the wrapping itself: with -w 0 the terminal wraps the line and
  # continuation lines lose the bullet indent. -w N keeps the hanging indent
  # aligned. It pads each line with trailing spaces, which are invisible.
  # The style must be passed explicitly: glow ignores the config's style when
  # stdout is a pipe and falls back to the colorless "notty" style.
  local width
  width=$(tput cols 2>/dev/null || echo 100)
  [[ -z "$width" || "$width" -lt 40 ]] && width=100
  print -r -- "$text" | glow -s dracula -w "$width"
}
alias '??'='noglob _ask'

# --- 4a. Git Aliases ---
alias gst='git status'
alias glog="git log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit"
alias gd='git diff'
alias ga='git add'
alias gc='git commit'
alias gcm='git commit -m'
alias gp='git push'
alias gl='git pull'

# Python
alias urm='uv run manage.py'
# --- 4b. Docker Aliases ---
alias dps='docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"'
alias dcup='docker-compose up -d'
alias dcdwn='docker-compose down'
alias dclog='docker-compose logs -f'

# --- 4c. Infrastructure & Tools ---
alias tf='terraform'
alias open='xdg-open'                    # Open files/dirs with the default app

# Clipboard (Wayland — wl-clipboard)
alias clip='wl-copy'                     # Copy stdin to clipboard
alias vclip='wl-paste'                   # Print clipboard contents
alias pbcopy='wl-copy'                   # macOS-style clipboard copy
alias pbpaste='wl-paste'                 # macOS-style clipboard paste

# --- 4d. Yazi (File Manager) ---
function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
	# Force generic TERM and clear TERM_PROGRAM to skip hanging WezTerm/WSL handshake
	# YAZI_ID=$$ ensures a unique session ID
	YAZI_ID=$$ TERM=xterm TERM_PROGRAM="" EDITOR="nvim" command yazi "$@" --cwd-file="$tmp"
	if cwd="$(cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
		cd -- "$cwd"
	fi
	rm -f -- "$tmp"
}

# --- 5. Environment Variables ---
export BAT_THEME="Catppuccin Mocha"
export FZF_DEFAULT_OPTS="$FZF_DEFAULT_OPTS \
  --color=fg:#cdd6f4,bg:#1e1e2e,hl:#cba6f7 \
  --color=fg+:#cdd6f4,bg+:#313244,hl+:#89dceb \
  --color=info:#89b4fa,prompt:#89dceb,pointer:#89dceb \
  --color=marker:#a6e3a1,spinner:#a6e3a1,header:#a6e3a1"

# API keys, tokens, and cloud project ids live in ~/.opencode-secrets (untracked).
[ -f "$HOME/.opencode-secrets" ] && source "$HOME/.opencode-secrets"

# Node/npm come from the system packages (nodejs, npm). nvm is intentionally
# not sourced: it added ~57ms to every shell (86% of startup) while managing
# no installed versions. Re-add the NVM_DIR block if you ever need it.

# --- 6. FZF Integration ---
source /usr/share/fzf/key-bindings.zsh
source /usr/share/fzf/completion.zsh

# Custom Shortcuts (FZF)
# Ctrl+F: Find Files (Global)
bindkey -r '^T'
bindkey '^F' fzf-file-widget
export FZF_CTRL_T_COMMAND='rg --files --hidden --glob "!.git/*" $HOME'
export FZF_CTRL_F_COMMAND="$FZF_CTRL_T_COMMAND"
export FZF_CTRL_F_OPTS="--preview 'bat --color=always --style=numbers --line-range :500 {}' --height 60% --layout=reverse --border"

# Ctrl+G: Go to Directory (Global)
bindkey '^G' fzf-cd-widget
export FZF_ALT_C_COMMAND='find $HOME -mindepth 1 -maxdepth 5 -type d \( -name .git -o -name node_modules -o -name .cache \) -prune -o -type d -print 2>/dev/null'
export FZF_ALT_C_OPTS="--height 40% --layout=reverse --border --preview 'tree -C {} | head -200'"

export FZF_DEFAULT_COMMAND='rg --files --hidden --glob "!.git/*"'
# Keep the Catppuccin colors from the FZF_DEFAULT_OPTS above; add layout flags
export FZF_DEFAULT_OPTS="$FZF_DEFAULT_OPTS --height 40% --layout=reverse --border"

# Tmux session switcher (fzf): tms
#   - Lists all tmux sessions via fzf for selection
#   - Inside tmux: switches to selected session
#   - Outside tmux: attaches to selected session
#   - If no sessions exist, creates a new one
tms() {
  if ! tmux has-session 2>/dev/null; then
    echo "No tmux sessions found. Creating a new session..."
    tmux new-session
    return
  fi
  local session
  session=$(tmux list-sessions -F "#{session_name}" 2>/dev/null | \
    fzf --prompt="tmux > " --height=40% --layout=reverse --border)
  if [[ -n "$session" ]]; then
    if [[ -n "$TMUX" ]]; then
      tmux switch-client -t "$session"
    else
      tmux attach-session -t "$session"
    fi
  fi
}

# Create a new tmux session: tmn [name]
#   - If no name given, prompts for one
#   - If inside tmux, creates and switches to the new session
#   - If outside tmux, creates and attaches to the new session
tmn() {
  local name="${1:-}"
  if [[ -z "$name" ]]; then
    echo -n "Session name: "
    read -r name
  fi
  if [[ -z "$name" ]]; then
    echo "No name given. Aborting."
    return 1
  fi
  if tmux has-session -t "$name" 2>/dev/null; then
    echo "Session '$name' already exists."
    return 1
  fi
  tmux new-session -d -s "$name"
  if [[ -n "$TMUX" ]]; then
    tmux switch-client -t "$name"
  else
    tmux attach-session -t "$name"
  fi
}

# Kill a tmux session (fzf): tmk
#   - Lists sessions with window count, attach state and creation time
#   - Preview shows the session's windows and its active pane
#   - Asks for confirmation before killing
#   - If the current session is selected, switches to another session first
tmk() {
  if ! tmux has-session 2>/dev/null; then
    echo "No tmux sessions found."
    return 1
  fi
  local fmt="#{session_name}"$'\t'"#{session_windows} windows"$'\t'
  fmt+="#{?session_attached,attached,detached}"$'\t'"created #{t/p:session_created}"
  local selection session current
  selection=$(tmux list-sessions -F "$fmt" 2>/dev/null | \
    fzf --prompt="✗ kill tmux > " \
      --header="enter: kill · esc: cancel" \
      --height=40% --layout=reverse --border --tabstop=4 \
      --delimiter=$'\t' --with-nth=1,2,3,4 \
      --color=prompt:#f38ba8,pointer:#f38ba8,hl:#f38ba8,header:#f38ba8 \
      --preview="tmux list-windows -t {1} -F '  #{?window_active,▶ ,  }#{window_index}: #{window_name} (#{window_panes} panes)' 2>/dev/null; echo; tmux capture-pane -ep -S -20 -t {1} 2>/dev/null" \
      --preview-window=right:55%:wrap)
  [[ -z "$selection" ]] && return 0
  session=${selection%%$'\t'*}

  if ! read -q "?Kill session '$session'? [y/N] "; then
    echo
    return 0
  fi
  echo

  # Killing the attached session would take this shell down with it — move the
  # client to another session first (no-op when it is the last one).
  if [[ -n "$TMUX" ]]; then
    current=$(tmux display-message -p '#S' 2>/dev/null)
    [[ "$session" == "$current" ]] && tmux switch-client -n 2>/dev/null
  fi

  if tmux kill-session -t "$session" 2>/dev/null; then
    printf '\033[38;2;243;139;168m✗ killed session %s\033[0m\n' "$session"
  else
    printf '\033[38;2;243;139;168m✗ session %s is already gone\033[0m\n' "$session"
  fi
}

# --- 7. Hardware/App Integration ---
if [[ "$TERM" != "linux" ]]; then
  # Report cwd via OSC7 so Kitty can open new tabs/windows in the same directory
  _osc7() {
    printf "\033]7;file://%s%s\033\\" "${HOST:-$(hostname)}" "$PWD"
  }
  add-zsh-hook chpwd _osc7
  _osc7
fi

# --- 8. Plugins & Prompt ---
# Highlighting & Suggestions Configuration
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=20
ZSH_AUTOSUGGEST_USE_ASYNC=1
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=244' # Grey color for suggestions

source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
# Custom Highlighting Colors (Catppuccin Mocha)
ZSH_HIGHLIGHT_STYLES[command]='fg=#89b4fa,bold'    # Catppuccin Blue
ZSH_HIGHLIGHT_STYLES[alias]='fg=#cba6f7,bold'      # Catppuccin Mauve
ZSH_HIGHLIGHT_STYLES[path]='fg=#a6e3a1,underline'   # Catppuccin Green
ZSH_HIGHLIGHT_STYLES[function]='fg=#94e2d5,bold'    # Catppuccin Teal

eval "$(starship init zsh)"
eval "$(zoxide init zsh)"

source "$HOME/.local/bin/env"
if command -v uv >/dev/null 2>&1; then
  eval "$(uv generate-shell-completion zsh)"
fi

# Navi (Interactive Cheat Sheet)
if command -v navi >/dev/null 2>&1; then
  eval "$(navi widget zsh)"
  bindkey '^N' _navi_widget
fi

# direnv — per-project environment variables
if command -v direnv >/dev/null 2>&1; then
  eval "$(direnv hook zsh)"
fi

# --- 9. Python Venv Auto-activation ---
# Automatically activates a .venv/venv when entering its project tree,
# and deactivates when leaving it. Only affects venvs found by walking
# up from the current directory; manual activation is left untouched.
_auto_venv() {
    local venv_dir

    # Walk up from PWD to find the nearest .venv or venv
    local dir="$PWD"
    while [[ "$dir" != "/" ]]; do
        if [[ -f "$dir/.venv/bin/activate" ]]; then
            venv_dir="$dir/.venv"
            break
        elif [[ -f "$dir/venv/bin/activate" ]]; then
            venv_dir="$dir/venv"
            break
        fi
        dir="${dir:h}"
    done

    if [[ -n "$venv_dir" ]]; then
        # Found a venv
        if [[ -z "$VIRTUAL_ENV" ]]; then
            # No venv active — activate
            source "$venv_dir/bin/activate"
            export AUTO_VENV="$venv_dir"
        elif [[ "$VIRTUAL_ENV" != "$venv_dir" && "$VIRTUAL_ENV" == "$AUTO_VENV" ]]; then
            # Switched to a different project while auto-activated — switch venvs
            deactivate
            source "$venv_dir/bin/activate"
            export AUTO_VENV="$venv_dir"
        fi
        # If VIRTUAL_ENV is set but doesn't match AUTO_VENV (manual activation), leave it alone
    else
        # No venv found in tree — deactivate if we auto-activated one
        if [[ -n "$VIRTUAL_ENV" && "$VIRTUAL_ENV" == "$AUTO_VENV" ]]; then
            deactivate
            unset AUTO_VENV
        fi
    fi
}

alias dea='deactivate'

# Run on startup so the initial directory is handled
_auto_venv

# Run on every directory change
add-zsh-hook chpwd _auto_venv



# opencode
export PATH="$HOME/.opencode/bin:$PATH"

# tmux session launchers
export PATH="$HOME/.local/bin/tmux-sessions:$PATH"


