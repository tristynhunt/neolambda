function __apps_scan --description 'Every desktop entry the launcher can see: id, file, name, shown|hidden, yours|override|system'
    # where entries live, highest priority first, yours then the systems
        # an entry is known by its file name and the first folder with it wins
        # so a file of yours with the same name as a system one replaces it (an override)
    set -l user_dir (set -q XDG_DATA_HOME[1]; and echo $XDG_DATA_HOME; or echo ~/.local/share)/applications
    set -l data_dirs /usr/local/share /usr/share
    set -q XDG_DATA_DIRS[1]; and set data_dirs (string split : -- $XDG_DATA_DIRS)
    set -l dirs
    for d in $user_dir $data_dirs/applications
        set d (string trim -r -c / -- $d)
        test -d $d; and not contains -- $d $dirs; and set -a dirs $d
    end

    set -l files
    for d in $dirs
        set -a files $d/*.desktop $d/*/*.desktop
    end
    test (count $files) -gt 0; or return

    # one awk over all of them in priority order, first file with an id wins
    awk -v dirs=(string join : -- $dirs) -v user=$user_dir '
        BEGIN { n = split(dirs, D, ":") }
        BEGINFILE {
            for (i = 1; i <= n; i++)
                if (index(FILENAME, D[i] "/") == 1) { rel = substr(FILENAME, length(D[i]) + 2); break }
            id = rel; gsub("/", "-", id)
            group = 0; name = ""; hidden = 0
        }
        /^\[/ { group = ($0 == "[Desktop Entry]"); next }
        group && name == "" && /^Name=/ { name = substr($0, 6) }
        group && /^(NoDisplay|Hidden)=true/ { hidden = 1 }
        ENDFILE {
            if (id in path) over[id] = 1
            else { order[++m] = id; path[id] = FILENAME; label[id] = name; hid[id] = hidden }
        }
        END {
            for (k = 1; k <= m; k++) {
                id = order[k]
                where = index(path[id], user "/") == 1 ? (over[id] ? "override" : "yours") : "system"
                print id "\t" path[id] "\t" (label[id] == "" ? id : label[id]) "\t" (hid[id] ? "hidden" : "shown") "\t" where
            }
        }' $files
end
