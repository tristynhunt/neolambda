# apps completions, subcommands then entries by file name with the name the launcher shows
set -l subs list info edit new hide unhide delete run default for dirs help
complete -c apps -f
complete -c apps -n "not __fish_seen_subcommand_from $subs" -a list -d 'every entry, or matching ones'
complete -c apps -n "not __fish_seen_subcommand_from $subs" -a info -d 'where it lives, what it runs and opens'
complete -c apps -n "not __fish_seen_subcommand_from $subs" -a edit -d 'edit in nvim (sudo for system ones)'
complete -c apps -n "not __fish_seen_subcommand_from $subs" -a new -d 'make an entry of your own'
complete -c apps -n "not __fish_seen_subcommand_from $subs" -a hide -d 'keep it out of the launcher'
complete -c apps -n "not __fish_seen_subcommand_from $subs" -a unhide -d 'bring it back'
complete -c apps -n "not __fish_seen_subcommand_from $subs" -a delete -d 'remove, hide or uninstall'
complete -c apps -n "not __fish_seen_subcommand_from $subs" -a run -d 'launch it'
complete -c apps -n "not __fish_seen_subcommand_from $subs" -a default -d 'what it opens by default, or make it so'
complete -c apps -n "not __fish_seen_subcommand_from $subs" -a for -d 'what opens a file or type'
complete -c apps -n "not __fish_seen_subcommand_from $subs" -a dirs -d 'where entries come from'
complete -c apps -n "not __fish_seen_subcommand_from $subs" -a help -d 'how to use it'
function __apps_complete_entries
    for r in (__apps_scan)
        set -l f (string split \t -- $r)
        printf '%s\t%s\n' (string replace -r '\.desktop$' '' -- $f[1]) $f[3]
    end
end
complete -c apps -n "__fish_seen_subcommand_from info edit hide unhide delete run default" -a '(__apps_complete_entries)'
complete -c apps -n "__fish_seen_subcommand_from for" -F
