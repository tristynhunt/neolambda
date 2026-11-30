# set before hyprland starts so it and every bind inherits them
fish_add_path -g ~/.local/bin ~/.cargo/bin ~/.spicetify
set -gx EDITOR nvim
set -gx SUDO_EDITOR nvim

# autologin on tty1 goes straight into hyprland
if status is-login; and test -z "$WAYLAND_DISPLAY"; and test "$XDG_VTNR" = 1; and command -q start-hyprland
    exec start-hyprland
end

if status is-interactive
    set -g fish_greeting
    set -gx BAT_THEME ansi
    set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"

    # ls shows sizes, how long ago things changed and git status
    # folder totals are slow so theyre opt in with lsz
    # -l adds permissions and owner, -G gives the icon grid
    function ls --wraps eza --description 'eza list with sizes; -l for everything, -G for a grid'
        if contains -- -G $argv; or contains -- --grid $argv
            eza --group-directories-first --icons=auto $argv
        else if string match -qr -- '^-[a-zA-Z]*l' $argv
            eza --group-directories-first --icons=auto --git --time-style=relative --header $argv
        else
            eza --long --no-permissions --no-user --group-directories-first --icons=auto --git --time-style=relative $argv
        end
    end
    alias lsz 'ls --total-size'
    alias lt 'eza --tree --level=2 --icons=auto --group-directories-first'
    alias q exit

    function multicd
        echo cd (string repeat -n (math (string length -- $argv[1]) - 1) ../)
    end
    abbr --add dotdot --regex '^\.\.+$' --function multicd

    # fetch in the first kitty window after login, the marker lives in /run so it resets each boot
    # ff shows it again
    alias ff fastfetch
    if test "$TERM" = xterm-kitty; and test -n "$XDG_RUNTIME_DIR"; and not test -e $XDG_RUNTIME_DIR/neo-fetched
        touch $XDG_RUNTIME_DIR/neo-fetched
        fastfetch
    end

    starship init fish | source
    zoxide init fish --cmd cd | source
    fzf --fish | source
    command -q mise; and mise activate fish | source
end
