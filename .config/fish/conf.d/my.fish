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

