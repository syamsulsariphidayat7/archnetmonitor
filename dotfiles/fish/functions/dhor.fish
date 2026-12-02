function dhor
    set -l prev $PWD
    cd /srv/http/me-cli-sunset; or return 1

    echo "🔄 Update repo..."
    if not git pull --rebase
        echo "✘ Update gagal"
        cd $prev
        return 1
    end
    echo "✔ Update selesai, running.."

    set -l py
    for candidate in .venv venv
        if test -x $candidate/bin/python
            set py $candidate/bin/python
            break
        end
    end
    if test -z "$py"
        echo "✘ venv tidak ditemukan (.venv/ atau venv/)"
        cd $prev
        return 1
    end

    $py main.py
    set -l code $status
    cd $prev
    return $code
end