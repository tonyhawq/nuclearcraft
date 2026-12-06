local style = data.raw["gui-style"].default

style.cyr_volume_progressbar_light_text = {
    type = "progressbar_style",
    parent = "production_progressbar",
    filled_font_color = {1, 1, 1},
}

style.cyr_volume_progressbar_dark_text = {
    type = "progressbar_style",
    parent = "production_progressbar",
    filled_font_color = {0, 0, 0},
}