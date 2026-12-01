set -g fish_greeting
set -q DOTFILES; or set -gx DOTFILES ~/dotfiles
fish_add_path -g ~/.local/bin ~/.opencode/bin

status is-interactive; or exit

command -q starship; and starship init fish | source

function fastfetch
    set -l pack (jq -r '.pack // ""' ~/.local/state/quickshell/settings.json 2>/dev/null)
    set -l f (find "$DOTFILES/local/stickers/$pack" -type f -not -path '*/logo/*' -iregex '.*\.\(png\|jpe?g\|webp\|gif\|txt\)' 2>/dev/null | shuf -n1)
    if string match -qi '*.txt' -- $f
        command fastfetch --logo-type file --logo $f $argv
    else
        test -n "$f"; and ln -sf $f ~/.cache/fastfetch_cover
        command fastfetch $argv
    end
end

fastfetch


# Added by Antigravity CLI installer
set -gx PATH "/home/ren/.local/bin" $PATH
