# apps
# find, inspect, edit, hide and remove the desktop entries the launcher lists, apps help for the rest
function apps --description 'Find, inspect, edit, hide and remove desktop entries (what the launcher lists)'
    set -l sub $argv[1]
    set -l rest $argv[2..-1]
    switch "$sub"
        case '' list ls
            __apps_list $rest
        case info
            set -l row (__apps_pick "$rest"); or return
            __apps_info $row
        case edit
            set -l row (__apps_pick "$rest"); or return
            __apps_edit $row
        case new add
            __apps_new $rest
        case hide
            set -l row (__apps_pick "$rest"); or return
            __apps_hide $row
        case unhide
            set -l row (__apps_pick "$rest"); or return
            __apps_unhide $row
        case delete remove rm
            set -l row (__apps_pick "$rest"); or return
            __apps_delete $row
        case run launch
            set -l row (__apps_pick "$rest"); or return
            __apps_run $row
        case default
            set -l row (__apps_pick "$rest[1]"); or return
            __apps_default $row $rest[2..-1]
        case for
            __apps_for $rest
        case dirs
            __apps_dirs
        case help -h --help
            __apps_help
        case '*'
            # anything else is a search, apps firefox lists whatever matches
            __apps_list $argv
    end
end

function __apps_help
    echo 'apps: the desktop entries your launcher lists (*.desktop files)

  apps [list] [text]         every entry, or the ones whose name or id has text in it
  apps info <app>            where it lives, what it runs, what it opens, which package owns it
  apps edit <app>            open it in nvim (a system one: edit your own copy, or the original with sudo)
  apps new <name> [command]  make one of your own:  apps new "Btop" kitty -e btop
  apps hide <app>            keep it out of the launcher without uninstalling anything
  apps unhide <app>          bring it back
  apps delete <app>          remove yours; for a system one: hide it, uninstall it, or delete with sudo
  apps run <app>             launch it
  apps default <app> [type…] what it opens by default; with types (or "all"), make it the default
  apps for <file|type>       what opens that file or type, and what else could
  apps dirs                  the folders entries come from

<app> is a name or file name, or part of one; with several matches (or none given) you pick in fzf.
Entries of yours live in ~/.local/share/applications and replace system ones with the same file name.'
end

# ---- finding entries ----

function __apps_user_dir
    echo (set -q XDG_DATA_HOME[1]; and echo $XDG_DATA_HOME; or echo ~/.local/share)/applications
end

function __apps_system_dirs
    set -l data_dirs /usr/local/share /usr/share
    set -q XDG_DATA_DIRS[1]; and set data_dirs (string split : -- $XDG_DATA_DIRS)
    for d in $data_dirs
        set d (string trim -r -c / -- $d)/applications
        test -d $d; and echo $d
    end
end

# the system file one of your entries replaces, if there is one
function __apps_system_file --argument-names id
    for d in (__apps_system_dirs)
        if test -f $d/$id
            echo $d/$id
            return
        end
    end
    return 1
end

# one entry (a row of __apps_scan) for a name, id or part of one, fzf if its ambiguous
function __apps_pick --argument-names query
    set -l rows (__apps_scan)
    set -l hits
    if test -n "$query"
        set -l q (string lower -- $query)
        set -l qid (string replace -r '\.desktop$' '' -- $q).desktop
        for r in $rows
            set -l f (string split \t -- $r)
            if test (string lower -- $f[1]) = $qid
                echo $r
                return
            end
        end
        for r in $rows
            set -l f (string split \t -- $r)
            test (string lower -- $f[3]) = $q; and set -a hits $r
        end
        if test (count $hits) -eq 0
            for r in $rows
                set -l f (string split \t -- $r)
                string match -qi -- "*$query*" $f[1] $f[3]; and set -a hits $r
            end
        end
    else
        set hits $rows
    end

    switch (count $hits)
        case 0
            echo "apps: nothing matches “$query”" >&2
            return 1
        case 1
            echo $hits
            return
    end
    if isatty stdin; and command -q fzf
        set -l id (for r in $hits
                set -l f (string split \t -- $r)
                printf '%s\t%s\t%s\n' $f[3] $f[1] $f[5]
            end | fzf --delimiter=\t --prompt 'app › ' --height=40% --layout=reverse --query "$query" | string split \t)[2]
        test -n "$id"; or return 1
        for r in $hits
            string match -q -- "$id"\t'*' $r; and echo $r; and return
        end
        return 1
    end
    echo "apps: several match “$query”; be more exact:" >&2
    for r in $hits
        set -l f (string split \t -- $r)
        printf '  %s  (%s)\n' $f[3] $f[1] >&2
    end
    return 1
end

# first value of a key in an entrys [Desktop Entry] group
function __apps_key --argument-names file key
    awk -v k=$key '/^\[/ { g = ($0 == "[Desktop Entry]"); next } g && index($0, k "=") == 1 { print substr($0, length(k) + 2); exit }' $file
end

function __apps_is_hidden --argument-names file
    test "$(__apps_key $file NoDisplay)" = true; or test "$(__apps_key $file Hidden)" = true
end

# sets a key in the [Desktop Entry] group, an empty value removes it
# writes through links so an entry from the repo changes there
function __apps_set_key --argument-names file key value
    set -l tmp (mktemp)
    awk -v k=$key -v v=$value '
        function put() { if (v != "" && !done) print k "=" v; done = 1 }
        /^\[/ { if (g) put(); g = ($0 == "[Desktop Entry]"); print; next }
        g && index($0, k "=") == 1 { put(); next }
        { print }
        END { if (g) put() }' $file >$tmp
    and command cat $tmp >$file
    command rm -f $tmp
end

# your own copy of a system entry which then replaces it
function __apps_copy_for_you --argument-names file id
    set -l udir (__apps_user_dir)
    mkdir -p $udir; and command cp $file $udir/$id; and echo $udir/$id
end

function __apps_trash
    command -q gio; and gio trash -- $argv 2>/dev/null; or command rm -f -- $argv
end

# after a change say if the entry has problems and refresh what opens what
function __apps_check --argument-names file
    if test -f $file; and command -q desktop-file-validate
        set -l problems (desktop-file-validate $file 2>&1 | string match -r '(?:error|warning): .*')
        if set -q problems[1]
            set_color yellow
            echo "desktop-file-validate has notes on $file:"
            set_color normal
            printf '  %s\n' $problems
        end
    end
    command -q update-desktop-database; and update-desktop-database -q (__apps_user_dir) 2>/dev/null
    return 0
end

# ---- the commands ----

function __apps_list
    set -l rows (__apps_scan)
    if set -q argv[1]
        set -l query "$argv"
        set -l keep
        for r in $rows
            set -l f (string split \t -- $r)
            string match -qi -- "*$query*" $f[1] $f[3]; and set -a keep $r
        end
        set rows $keep
    end
    if not set -q rows[1]
        echo "apps: nothing matches “$argv”" >&2
        return 1
    end

    # by name the way the launcher shows them
    set -l sorted (for r in $rows
            set -l f (string split \t -- $r)
            printf '%s\t%s\n' (string lower -- $f[3]) $r
        end | sort -f | string replace -r '^[^\t]*\t' '')
    set -l w 0
    for r in $sorted
        set -l n (string length -- (string split \t -- $r)[3])
        test $n -gt $w; and set w $n
    end
    test $w -gt 34; and set w 34

    set -l shown 0
    for r in $sorted
        set -l f (string split \t -- $r)
        test $f[4] = shown; and set shown (math $shown + 1)
        test $f[4] = shown; and set_color --bold; or set_color brblack
        printf '%s' (string pad -r -w $w -- (string shorten -m $w -- $f[3]))
        set_color normal
        set_color brblack
        printf '  %s' (string replace -r '\.desktop$' '' -- $f[1])
        switch $f[5]
            case yours
                set_color green
                printf '  yours'
            case override
                set_color magenta
                printf '  yours, replacing the system one'
        end
        if test $f[4] = hidden
            set_color brblack
            printf '  hidden'
        end
        set_color normal
        echo
    end
    set_color brblack
    set -l n (count $sorted)
    echo $n (test $n -eq 1; and echo entry; or echo entries)", $shown in the launcher · apps info <app> for more"
    set_color normal
end

function __apps_info --argument-names row
    set -l f (string split \t -- $row)
    set -l id $f[1]
    set -l file $f[2]

    set_color --bold
    printf '%s' $f[3]
    set_color normal
    set_color brblack
    echo "  $id"
    set_color normal

    function __apps_field --argument-names label value
        test -n "$value"; or return
        set_color brblack
        printf '  %-11s' $label
        set_color normal
        echo $value
    end

    __apps_field file $file
    test -L $file; and __apps_field 'links to' (readlink -f $file)
    switch $f[5]
        case system
            set -l pkg (pacman -Qoq $file 2>/dev/null)
            __apps_field from (test -n "$pkg"; and echo "the $pkg package"; or echo "no package: added by hand")
        case override
            __apps_field from "you, replacing "(__apps_system_file $id)
        case yours
            __apps_field from you
    end
    __apps_field launcher (test $f[4] = shown; and echo shown; or echo "hidden (NoDisplay or Hidden is set)")
    __apps_field kind (__apps_key $file GenericName)
    __apps_field about (__apps_key $file Comment)
    set -l exec (__apps_key $file Exec)
    test "$(__apps_key $file Terminal)" = true; and set exec "$exec   (in a terminal)"
    __apps_field runs $exec
    __apps_field icon (__apps_key $file Icon)
    __apps_field categories (__apps_key $file Categories | string trim -r -c ';' | string replace -a ';' ', ')
    __apps_field keywords (__apps_key $file Keywords | string trim -r -c ';' | string replace -a ';' ', ')
    __apps_field actions (__apps_key $file Actions | string trim -r -c ';' | string replace -a ';' ', ')
    set -l types (__apps_key $file MimeType | string trim -r -c ';' | string split ';')
    if set -q types[1]
        set -l more ''
        test (count $types) -gt 6; and set more " and "(math (count $types) - 6)" more"
        __apps_field opens (string join ', ' -- $types[1..6])$more
    end
    set -l defs (__apps_defaults_of $id)
    set -q defs[1]; and __apps_field default (string join ', ' -- $defs)
    functions -e __apps_field
end

# the types this entry is the default for, from your mimeapps.list
function __apps_defaults_of --argument-names id
    set -l list (set -q XDG_CONFIG_HOME[1]; and echo $XDG_CONFIG_HOME; or echo ~/.config)/mimeapps.list
    test -f $list; or return
    awk -v id=$id '
        /^\[/ { g = ($0 == "[Default Applications]"); next }
        g && index($0, "=") {
            i = index($0, "="); n = split(substr($0, i + 1), a, ";")
            for (j = 1; j <= n; j++) if (a[j] == id) print substr($0, 1, i - 1)
        }' $list
end

function __apps_edit --argument-names row
    set -l f (string split \t -- $row)
    set -l id $f[1]
    set -l file $f[2]
    set -l editor nvim
    set -q EDITOR[1]; and set editor (string split ' ' -- $EDITOR)

    if test $f[5] = system
        set -l pkg (pacman -Qoq $file 2>/dev/null)
        echo "$f[3] is a system entry"(test -n "$pkg"; and echo " from the $pkg package")":"
        echo "  c  edit your own copy, which replaces it (updates leave yours alone)"
        echo "  s  edit the system file itself, with sudo"(test -n "$pkg"; and echo " ($pkg's next update puts it back)")
        read -l -P 'c, s or q? [c] ' answer; or return 1
        switch (string lower -- "$answer")
            case '' c
                set file (__apps_copy_for_you $file $id); or return 1
            case s
                sudoedit $file; or return 1
                __apps_check $file
                return
            case '*'
                return 1
        end
    end
    $editor $file
    __apps_check $file
end

function __apps_new
    if not set -q argv[1]
        echo 'usage: apps new <name> [command…]   e.g.  apps new "Btop" kitty -e btop' >&2
        return 1
    end
    set -l name $argv[1]
    set -l exec (string join ' ' -- $argv[2..-1])
    test -n "$exec"; or set exec command-to-run
    set -l slug (string lower -- $name | string replace -ra '[^a-z0-9._-]+' '-' | string trim -c -)
    set -l udir (__apps_user_dir)
    set -l file $udir/$slug.desktop
    if test -e $file
        echo "apps: $file already exists; apps edit $slug" >&2
        return 1
    end
    mkdir -p $udir
    printf '%s\n' '[Desktop Entry]' Type=Application "Name=$name" Comment= "Exec=$exec" \
        Icon=application-x-executable Terminal=false 'Categories=Utility;' >$file
    set -l editor nvim
    set -q EDITOR[1]; and set editor (string split ' ' -- $EDITOR)
    $editor $file
    __apps_check $file
    echo "made $file"
end

function __apps_hide --argument-names row
    set -l f (string split \t -- $row)
    set -l file $f[2]
    if test $f[4] = hidden
        echo "$f[3] is already hidden"
        return
    end
    if test $f[5] = system
        set file (__apps_copy_for_you $file $f[1]); or return 1
    end
    test -L $file; and echo "(this one comes from your dotfiles, so the change is made there)"
    __apps_set_key $file NoDisplay true
    __apps_check $file
    echo "$f[3] won't show in the launcher now · apps unhide "(string replace -r '\.desktop$' '' -- $f[1])" brings it back"
end

function __apps_unhide --argument-names row
    set -l f (string split \t -- $row)
    set -l id $f[1]
    set -l file $f[2]
    if test $f[4] = shown
        echo "$f[3] isn't hidden"
        return
    end
    set -l sys (__apps_system_file $id)
    if test $f[5] = system
        # its own package hides it so a showing copy of yours replaces it
        set file (__apps_copy_for_you $file $id); or return 1
        __apps_set_key $file Hidden ''
        __apps_set_key $file NoDisplay false
    else
        __apps_set_key $file Hidden ''
        if test -n "$sys"; and __apps_is_hidden $sys
            __apps_set_key $file NoDisplay false
        else
            __apps_set_key $file NoDisplay ''
            # nothing of yours left but a plain copy so go back to the systems own
            if test -n "$sys"; and cmp -s $file $sys
                __apps_trash $file
            end
        end
    end
    __apps_check $file
    echo "$f[3] shows in the launcher again"
end

function __apps_delete --argument-names row
    set -l f (string split \t -- $row)
    set -l file $f[2]
    switch $f[5]
        case yours
            if test -L $file
                set -l target (readlink -f $file)
                echo "$f[3] comes from your dotfiles: $target"
                read -l -P 'Delete it there too? (git can bring it back) [y/N] ' answer; or return 1
                string match -qi y -- $answer; or return 1
                command rm -f $file $target
            else
                read -l -P "Move $file to the trash? [y/N] " answer; or return 1
                string match -qi y -- $answer; or return 1
                __apps_trash $file
            end
            echo "deleted $f[3]"
        case override
            read -l -P "Remove your version of $f[3], so the system's comes back? [y/N] " answer; or return 1
            string match -qi y -- $answer; or return 1
            __apps_trash $file
            echo "removed yours; the system's $f[3] is back"
        case system
            set -l pkg (pacman -Qoq $file 2>/dev/null)
            echo "$f[3] is a system entry"(test -n "$pkg"; and echo " from the $pkg package")":"
            echo "  h  hide it from the launcher (nothing is uninstalled; apps unhide undoes it)"
            test -n "$pkg"; and echo "  u  uninstall $pkg (sudo pacman -Rns $pkg)"
            echo "  d  delete the file with sudo"(test -n "$pkg"; and echo " ($pkg's next update puts it back)")
            read -l -P 'h, u, d or q? [h] ' answer; or return 1
            switch (string lower -- "$answer")
                case '' h
                    __apps_hide $row
                    return
                case u
                    test -n "$pkg"; or return 1
                    sudo pacman -Rns $pkg; or return 1
                case d
                    sudo rm -f $file; or return 1
                    echo "deleted $file"
                case '*'
                    return 1
            end
    end
    __apps_check $file
end

function __apps_run --argument-names row
    set -l id (string replace -r '\.desktop$' '' -- (string split \t -- $row)[1])
    gtk-launch $id >/dev/null 2>&1 &
    disown
end

function __apps_default --argument-names row
    set -l f (string split \t -- $row)
    set -l id $f[1]
    set -l types $argv[2..-1]
    if not set -q types[1]
        set -l defs (__apps_defaults_of $id)
        if set -q defs[1]
            echo "$f[3] opens these by default:"
            printf '  %s\n' $defs
        else
            echo "$f[3] isn't the default for anything"
        end
        set -l can (__apps_key $f[2] MimeType | string trim -r -c ';' | string split ';')
        set -q can[1]; and echo "it can open "(count $can)" types · apps default "(string replace -r '\.desktop$' '' -- $id)" all  makes it the default for all of them"
        return
    end
    if test "$types" = all
        set types (__apps_key $f[2] MimeType | string trim -r -c ';' | string split ';')
        if not set -q types[1]
            echo "apps: $f[3] doesn't list any types it opens" >&2
            return 1
        end
    end
    xdg-mime default $id $types; or return 1
    echo "$f[3] is now the default for: "(string join ', ' -- $types)
end

function __apps_for
    if not set -q argv[1]
        echo 'usage: apps for <file|type>   e.g.  apps for notes.pdf   apps for image/png' >&2
        return 1
    end
    set -l type $argv[1]
    if test -e $type
        set type (xdg-mime query filetype $type)
    end
    set -l def (xdg-mime query default $type)
    echo "$type"
    set_color brblack
    printf '  %-11s' default
    set_color normal
    if test -n "$def"
        set -l row (__apps_scan | string match -- "$def"\t'*')
        echo (test -n "$row"; and echo (string split \t -- $row)[3]" ($def)"; or echo $def)
    else
        echo 'nothing set'
    end
    # every entry that lists the type in one pass
    set -l rows (__apps_scan)
    set -l paths
    for r in $rows
        set -a paths (string split \t -- $r)[2]
    end
    set -l able (awk -v t=$type '
        FNR == 1 { g = 0 }
        /^\[/ { g = ($0 == "[Desktop Entry]"); next }
        g && /^MimeType=/ { n = split(substr($0, 10), a, ";"); for (i = 1; i <= n; i++) if (a[i] == t) { print FILENAME; nextfile } }' $paths)
    set -l others
    for r in $rows
        set -l f (string split \t -- $r)
        test $f[1] = "$def"; and continue
        contains -- $f[2] $able; and set -a others "$f[3] ($f[1])"
    end
    if set -q others[1]
        set_color brblack
        printf '  %-11s' 'also opens'
        set_color normal
        string join ', ' -- $others
    end
end

function __apps_dirs
    for d in (__apps_user_dir) (__apps_system_dirs)
        set -l n (count $d/*.desktop)
        set_color brblack
        printf '%4s  ' $n
        set_color normal
        echo $d
    end
end
