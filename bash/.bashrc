#
# ~/.bashrc
#

[[ -f ~/.bash_functions ]] && . ~/.bash_functions
[[ -f ~/.bash_functions_extra ]] && . ~/.bash_functions_extra
[[ -f ~/.bashrc_extra ]] && . ~/.bashrc_extra

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# She comes in colours everywhere...
alias exa='exa --icons=always --git'
alias eza='eza --icons=always --git'
alias ll='eza --long'
alias llr='eza --long --sort=newest'
alias lt='eza --tree'
alias ls='ls --color=always'
alias grep='grep --color=always'
alias pacman='pacman --color=always'
export LESS='--RAW-CONTROL-CHARS'

alias printer-settings='system-config-printer'

# Enable bash completion in interactive shells
if [ -f /etc/bash_completion ]; then
  . /etc/bash_completion
fi

# Enable extra git info in prompt if we are within a git repo.
if [ -f /usr/share/git/completion/git-prompt.sh ]; then
  source /usr/share/git/completion/git-prompt.sh
fi

if [ -f ~/.bash_prompt ]; then
  source ~/.bash_prompt
fi

if [ -f /home/linuxbrew/.linuxbrew/bin/brew ]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv bash)"
fi

# cargo
if [ -f "$HOME/.cargo/env" ]; then
  . "$HOME/.cargo/env"
fi

# mise
if command -v mise &>/dev/null; then
  eval "$(mise activate bash)"
fi

# navi
if command -v navi &>/dev/null; then
  eval "$(navi widget bash)"
fi

# zoxide
if command -v zoxide &>/dev/null; then
  eval "$(zoxide init bash)"
fi

# Overriding PATH after `pyenv init -`'s PATH overriding.
path_prepend "${HOME}/.local/bin"
if [ -d "/snap/bin" ]; then
  path_prepend "/snap/bin"
fi

# Python, virtualenv
alias pycov='pytest --cov=$(basename ${PWD}) --cov-report=html --cov-branch'
alias pytestv='pytest -svv --showlocals --log-cli-level=DEBUG --log-format="%(name)-25s %(lineno)4d %(levelname)-8s %(message)s"'
alias githubize='git rebase --ignore-date origin/master'
alias sed='sed --follow-symlinks'
alias gitsed='git-iter sed --follow-symlinks'
alias ssh='TERM=ansi ssh'
alias gl='glab-tui'

# History
shopt -s histappend # Append current shell's history to .bash_history instead of wiping out what was already in it.
shopt -s cmdhist    # Save multi-line commands as a single-line one.
HISTFILESIZE=1000000
HISTSIZE=1000000
HISTCONTROL=ignoreboth # Prevent both duplicate and space-prefixed commands to make history.
HISTIGNORE='bg:fg:history'
