# Tambahkan ke ~/.zshrc

# Enable prompt substitution
setopt PROMPT_SUBST

# Load vcs_info for git
autoload -Uz vcs_info
zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' formats '%b'
zstyle ':vcs_info:git:*' actionformats '%b|%a'

# Git status functions
git_dirty() {
    # Cek dirty files yang BELUM staged
    [[ -n $(git diff --name-only 2>/dev/null) ]] && echo "dirty"
}

git_untracked() {
    [[ -n $(git ls-files --others --exclude-standard 2>/dev/null) ]] && echo "*"
}

git_staged() {
    git diff --cached --quiet 2>/dev/null || echo "staged"
}

git_stash() {
    [[ -n $(git stash list 2>/dev/null) ]] && echo "~"
}

git_upstream() {
    local upstream=$(git rev-parse --abbrev-ref @{u} 2>/dev/null)
    [[ -z $upstream ]] && return
    
    local ahead=$(git rev-list --count @{u}..HEAD 2>/dev/null)
    local behind=$(git rev-list --count HEAD..@{u} 2>/dev/null)
    
    if [[ $ahead -gt 0 && $behind -gt 0 ]]; then
        echo "<>"
    elif [[ $ahead -gt 0 ]]; then
        echo ">"
    elif [[ $behind -gt 0 ]]; then
        echo "<"
    else
        echo "="
    fi
}

# Git prompt builder
git_prompt() {
    git rev-parse --git-dir >/dev/null 2>&1 || return

    vcs_info
    local branch="%F{10}$vcs_info_msg_0_%f"
    [[ -z $vcs_info_msg_0_ ]] && return

    local git_status=""
    local dirty=$(git_dirty)
    local untracked=$(git_untracked)
    local staged=$(git_staged)
    local stash=$(git_stash)
    local upstream=$(git_upstream)

    [[ -n $dirty || -n $untracked || -n $staged || -n $stash ]] && git_status=":"
    [[ -n $staged ]] && git_status+="%F{10}$staged%f"
    [[ -n $dirty ]] && git_status+="%F{9}$dirty%f"
    [[ -n $stash ]] && git_status+="$stash"
    [[ -n $untracked ]] && git_status+="%F{12}$untracked%f"
    [[ -n $upstream ]] && git_status+="$upstream"

    echo "($branch$git_status) "
}

prompt_pwd() {
    echo ${(%):-%~} | sed 's:\([^/]\)[^/]*/:\1/:g'
}

# Check if in SSH or container (run once)
if [[ -z $PROMPT_HOST ]]; then
    PROMPT_HOST=""
    [[ -n $SSH_TTY ]] && PROMPT_HOST="%F{cyan}%n%f@%F{cyan}%m%f:"
fi

# Virtualenv
virtualenv_prompt() {
    [[ -n $VIRTUAL_ENV ]] && echo "%F{11}${VIRTUAL_ENV:t} "
}

export VIRTUAL_ENV_DISABLE_PROMPT=1

# Left prompt
PROMPT='$PROMPT_HOST%F{10}$(prompt_pwd)%f %(#.#.>) '

# Right prompt with command duration
preexec() {
    timer=$(($(date +%s%3N)))
}

precmd() {
    vcs_info
    
    if [[ -n $timer ]]; then
        local now=$(($(date +%s%3N)))
        local duration=$((now - timer))
        
        if [[ $duration -ge 3600000 ]]; then
            RPROMPT_DURATION=$(printf "%.1fhr" $((duration / 3600000.0)))
        elif [[ $duration -ge 60000 ]]; then
            RPROMPT_DURATION=$(printf "%.1fmin" $((duration / 60000.0)))
        elif [[ $duration -ge 1000 ]]; then
            RPROMPT_DURATION=$(printf "%.1fs" $((duration / 1000.0)))
        elif [[ $duration -ge 100 ]]; then
            RPROMPT_DURATION="${duration}ms"
        else
            RPROMPT_DURATION=""
        fi
        unset timer
    fi
}

# Right prompt
RPROMPT='${RPROMPT_DURATION:+$RPROMPT_DURATION }%F{9}%(?..[%?] )$(virtualenv_prompt)%f$(git_prompt)%F{8}%T%f'

# Lines configured by zsh-newuser-install
HISTFILE=~/.histfile
HISTSIZE=1000
SAVEHIST=1000
bindkey -e
# End of lines configured by zsh-newuser-install
# The following lines were added by compinstall
zstyle :compinstall filename '/home/greneboy/.zshrc'

autoload -Uz compinit
compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
# End of lines added by compinstall


typeset -A ZSH_HIGHLIGHT_STYLES

# Commands
ZSH_HIGHLIGHT_STYLES[command]='fg=10'
ZSH_HIGHLIGHT_STYLES[alias]='fg=10'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=10'
ZSH_HIGHLIGHT_STYLES[function]='fg=10'

# Precommand
ZSH_HIGHLIGHT_STYLES[precommand]='fg=5'

# Reserved
ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=5'

# Strings
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=11'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=11'

# Paths
ZSH_HIGHLIGHT_STYLES[path]='fg=12'

# Options
ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg=11'
ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg=11'

# Error
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=9,bold'


# Plugins n stuff
source ~/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh
source ~/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
