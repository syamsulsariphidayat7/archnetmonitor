# Commands to run in interactive sessions can go here
if status is-interactive
    # Use starship
    function starship_transient_prompt_func
        starship module character
    end
    if test "$TERM" != "linux"
        starship init fish | source
        enable_transience
    end

    # Colors — kirim sequences.txt HANYA kalau berubah sejak terakhir dikirim.
    # (cat file ini tiap shell bikin kitty sibuk ~1 detik memproses ~40 OSC,
    #  sehingga output sesudahnya ikut ke-block. Diukur 2026-10-04.)
    set -l seq_file ~/.local/state/quickshell/user/generated/terminal/sequences.txt
    if test -f $seq_file
        set -l win_id $KITTY_WINDOW_ID
        if test -z "$win_id"
            set win_id no_kitty
        end
        mkdir -p ~/.cache
        set -l seq_cache ~/.cache/fish-sequences-$win_id.state
        set -l cur (stat -c '%Y:%s' $seq_file 2>/dev/null)
        set -l old ''
        if test -f $seq_cache
            set old (cat $seq_cache 2>/dev/null)
        end
        if test "$cur" != "$old"
            cat $seq_file 2>/dev/null
            echo $cur > $seq_cache
        end
    end

    # Aliases
    # kitty doesn't clear properly so we need to do this weird printing
    alias clear "printf '\033[2J\033[3J\033[1;1H'"
    alias celar "printf '\033[2J\033[3J\033[1;1H'"
    alias claer "printf '\033[2J\033[3J\033[1;1H'"
    alias pamcan pacman
    alias q 'qs -c ii'
    if test "$TERM" != "linux"
        alias ls 'eza --icons=auto'
    end
    if test "$TERM" = "xterm-kitty"
        alias ssh 'kitten ssh'
    end

    # --- dibawa dari config-2 ---
    # fastfetch tiap shell interaktif baru.
    # Catatan: di config-2 ini di luar blok interactive, sehingga ikut jalan
    # di shell non-interaktif (memperlambat script). Di sini dipindah ke dalam.
    if type -q fastfetch
        # if type -q lolcat
        #     fastfetch | lolcat
        # else
            fastfetch
        # end
    end
end

# --- dibawa dari config-2 ---
# Typing animation function
function typer
    for c in (string split '' $argv)
        echo -n $c
        sleep 0.01
    end
    echo
end

# Custom greeting (menggantikan `set fish_greeting` yang kosong di config-1)
function fish_greeting
    set_color cyan
    typer "👋 Hello, "(whoami)"@"(hostname)
    set_color yellow
    typer "📅 "(date '+%A, %d %B %Y %H:%M:%S')
    set_color normal
end

# Catatan: fungsi fish_prompt manual dari config-2 TIDAK dibawa,
# karena Starship menimpanya — dia cuma dead code.
