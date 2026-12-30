if test -f /usr/share/cachyos-fish-config/cachyos-config.fish
    source /usr/share/cachyos-fish-config/cachyos-config.fish
end

# Skip greeting in Alacritty
if test "$TERM" = alacritty; or set -q ALACRITTY_WINDOW_ID; or set -q ALACRITTY_SOCKET
    function fish_greeting
    end
end

if test -d "$HOME/.local/bin"
    fish_add_path "$HOME/.local/bin"
end
