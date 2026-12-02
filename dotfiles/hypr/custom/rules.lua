-- Active 0.8, inactive 0.8, fullscreen 1.0 regardless of other rules:
hl.window_rule({
  match   = { class = '.*' },
  opacity = "0.9 0.8",
})

hl.window_rule({
  match   = { class = "kitty" },
  opacity = "0.8 override 0.7 override",
})
