function !!
    if test -n "$history[1]"
        eval sudo $history[1]
    else
        echo "No history for sudo"
    end
end

set -U ria /mnt/c/Users/RibosomeK/
set -U doc /mnt/c/Users/RibosomeK/Documents
set -U don /mnt/c/Users/RibosomeK/Downloads
set -U pic /mnt/c/Users/RibosomeK/Pictures
set -U vid /mnt/c/Users/RibosomeK/Videos

set -U myfish $HOME/.config/fish/conf.d/my.fish
set -U myvi $HOME/.config/nvim/init.lua

alias vi=nvim
alias dotfiles='/usr/bin/git --git-dir="$HOME/.dotfiles/" --work-tree="$HOME"'

set -gx ANTHROPIC_BASE_URL https://api.deepseek.com/anthropic
set -gx ANTHROPIC_AUTH_TOKEN (cat ~/.config/deepseek_api_key 2>/dev/null)
set -gx ANTHROPIC_MODEL "deepseek-flash[1m]"
set -gx ANTHROPIC_DEFAULT_OPUS_MODEL "deepseek-flash[1m]"
set -gx ANTHROPIC_DEFAULT_SONNET_MODEL "deepseek-flash[1m]"
set -gx ANTHROPIC_DEFAULT_HAIKU_MODEL deepseek-flash
set -gx CLAUDE_CODE_SUBAGENT_MODEL deepseek-flash
set -gx CLAUDE_CODE_EFFORT_LEVEL max
set -gx CLAUDE_CODE_AUTO_COMPACT_WINDOW 786432

function tmux
    command tmux -f ~/.config/tmux/tmux.conf $argv
end

if status is-interactive; and not set -q TMUX
    tmux new-session -A -s fish
end

function pwsh
    pwsh.exe -WorkingDirectory '~' $argv
end
