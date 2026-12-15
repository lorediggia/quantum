local function rule(name, match, effects)
    effects.name, effects.match = name, match
    hl.window_rule(effects)
end
local function float(w, h) return { float = true, center = true, size = { w, h } } end

rule("dialogs", { class = [[.*(xdg-desktop-portal-gtk|zenity|kdialog).*]] },         float(800, 600))
rule("pickers", { title = [[^(Open|Save|Select).*$]] },          float(900, 600))
rule("games",   { class = [[^(steam_app_.*|gamescope|.*\.exe)$]] },                  { no_blur = true, rounding = 0 })
rule("media",   { class = [[^(mpv|vlc|io\.mpv\.Mpv|org\.videolan\.VLC)$]] },         { no_blur = true })

for name, namespace in pairs({ shell = "^quickshell", picker = "^hyprpicker$", slurp = "^selection$" }) do
    hl.layer_rule({ name = name, match = { namespace = namespace }, no_anim = true })
end
