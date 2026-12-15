hl.on("hyprland.start", function()
    for _, cmd in ipairs({ "killall -q xdg-desktop-portal; /usr/lib/xdg-desktop-portal", "/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1",
                           "awww-daemon", "wallpaper", "quickshell", "hypridle", "gamewatch", "nautilus --gapplication-service" }) do hl.exec_cmd(cmd) end
end)
