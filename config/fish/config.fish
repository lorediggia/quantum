set -g fish_greeting
set -q DOTFILES; or set -gx DOTFILES ~/dotfiles
fish_add_path -g ~/.local/bin
set -p fish_function_path $DOTFILES/local/fish

status is-interactive; or exit

function fish_prompt
    set -l c (test $status -eq 0; and echo blue; or echo red)
    set -l p (string replace -r -- '^'(string escape --style=regex -- $HOME)'(?=/|$)' '~' $PWD)
    set -l d (string split -n / -- $p)
    test (count $d) -gt 3; and set p …/(string join / $d[-3..-1])
    echo -ns \n (set_color blue)  (set_color -o -b blue white) ' '" $p " (set_color normal) (set_color blue)  (set_color normal) ' ' (set_color -o $c) ❯ (set_color normal) ' '
end

function fastfetch
    set -l s ~/.local/state/quickshell/settings.json
    set -l pack (test -r $s; and string match -rg '"pack":\s*"([^"]*)"' < $s)
    set -l f $DOTFILES/local/stickers/$pack/**
    set -q f[1]; and set f (string match -ri '^(?!.*/logo/).*\.(?:png|jpe?g|webp|gif|txt)$' -- $f)
    set -q f[1]; and set f (random choice $f)
    switch (string lower -- "$f")
        case ''
            command fastfetch $argv
        case '*.txt'
            command fastfetch --logo-type file --logo $f $argv
        case '*'
            command fastfetch --logo $f $argv
    end
end

fastfetch
