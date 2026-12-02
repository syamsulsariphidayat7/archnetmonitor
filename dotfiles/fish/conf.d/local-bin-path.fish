# Tambahkan ~/.local/bin ke PATH (untuk script user).
# --global: cukup untuk sesi ini; dijalankan ulang tiap shell via conf.d,
# tanpa menulis ke fish_variables.
fish_add_path --global $HOME/.local/bin
