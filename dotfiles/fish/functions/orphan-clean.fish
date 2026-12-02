function orphan-clean --description 'Hapus paket orphan'
    set -l pkgs (pacman -Qtdtq)
    if test -z "$pkgs"
        echo "Tidak ada orphan."
        return 0
    end
    sudo pacman -Rns $pkgs
end
