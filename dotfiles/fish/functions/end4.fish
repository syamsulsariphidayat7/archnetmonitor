function end4
    set repo ~/dots-hyprland
    set status_file ~/.cache/end4_update_status

    mkdir -p ~/.cache
    test -f $status_file; or echo 0 > $status_file

    function __end4_install --inherit-variable repo --inherit-variable status_file
        echo "▶ Running setup..."
        if ./setup install
            echo 0 > $status_file
            echo "✅ Status reset"
        else
            echo "❌ Setup gagal, status tidak di-reset"
            return 1
        end
    end

    pushd $repo; or return

    # Mode paksa
    if test "$argv[1]" = install
        echo "▶ Force install mode"
        __end4_install
        set rc $status
        popd
        functions -e __end4_install
        return $rc
    end

    set update_status (cat $status_file)

    echo "🔄 Update repo..."
    set old (git rev-parse HEAD)
    if not git pull --rebase
        echo "❌ git pull gagal (cek konflik / perubahan lokal)"
        popd
        functions -e __end4_install
        return 1
    end

    if test "$old" != (git rev-parse HEAD)
        echo "⚠ Ada perubahan di repo"
        set update_status (math "$update_status + 1")
        echo $update_status > $status_file
        echo "⏳ Belum install sebanyak: $update_status kali"

        read -P "▶ Jalankan setup sekarang? (y/N): " answer
        if string match -qri '^y(es)?$' -- $answer
            __end4_install
        else
            echo "⏭ Setup dilewati"
            echo "⚠ Total belum update: $update_status kali"
        end
    else
        echo "▶ Tidak ada perubahan"
        echo "⚠ Total belum update: $update_status kali"
    end

    popd
    functions -e __end4_install
end