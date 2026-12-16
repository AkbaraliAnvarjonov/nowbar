# dmgbuild sozlamasi: release.sh chaqiradi (python3 -m dmgbuild -s scripts/dmg-settings.py -D app=... ...).
# Oyna 660x400, fon assets/dmg-background.tiff (Assets.swift dagi DMGBackground), strelka belgilar orasida.
import os

app = defines["app"]  # noqa: F821 - dmgbuild beradi
name = os.path.basename(app)

format = "UDZO"
files = [app]
symlinks = {"Applications": "/Applications"}
hide_extension = [name]

background = "assets/dmg-background.tiff"
icon = "assets/AppIcon.icns"  # disk belgisi
window_rect = ((200, 120), (660, 400))
default_view = "icon-view"
show_status_bar = False
show_tab_view = False
show_toolbar = False
show_pathbar = False
show_sidebar = False
icon_size = 112
text_size = 13
icon_locations = {name: (180, 200), "Applications": (480, 200)}
