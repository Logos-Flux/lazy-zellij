# Fish completions for zj (lazy-zellij imperative helper)

function __zj_zellij_sessions
    if type -q zellij
        zellij list-sessions --short --no-formatting 2>/dev/null | string replace -r '$' '\tZellij session'
    end
    return 0
end

function __zj_systemd_units
    if type -q systemctl
        systemctl --user list-units --type=service --all 'zellij@*' --no-legend --no-pager 2>/dev/null \
            | string match -r 'zellij@([^\s]+)\.service' --groups-only \
            | string replace -r '$' '\tsystemd unit'
    end
    return 0
end

function __zj_sessions
    __zj_zellij_sessions
    __zj_systemd_units
end

complete -c zj -f

# Top-level flags, subcommands, and bare session names
complete -c zj -n "__fish_use_subcommand" -s h -l help -d 'Show help message'
complete -c zj -n "__fish_use_subcommand" -a "ls" -d 'List sessions (zellij + systemd-managed)'
complete -c zj -n "__fish_use_subcommand" -a "list" -d 'List sessions (zellij + systemd-managed)'
complete -c zj -n "__fish_use_subcommand" -a "new" -d 'Create a detached session (no attach)'
complete -c zj -n "__fish_use_subcommand" -a "up" -d 'Enable and start systemd-managed session'
complete -c zj -n "__fish_use_subcommand" -a "down" -d 'Stop and disable systemd-managed session'
complete -c zj -n "__fish_use_subcommand" -a "kill" -d 'Kill a running session'
complete -c zj -n "__fish_use_subcommand" -a "rm" -d 'Delete an exited session from resurrection list'
complete -c zj -n "__fish_use_subcommand" -a "delete" -d 'Delete an exited session from resurrection list'
complete -c zj -n "__fish_use_subcommand" -a "units" -d 'List zellij@* systemd units'
complete -c zj -n "__fish_use_subcommand" -a "attach" -d 'Attach to a session (default: main)'
complete -c zj -n "__fish_use_subcommand" -a "a" -d 'Attach to a session (default: main)'
complete -c zj -n "__fish_use_subcommand" -a "help" -d 'Show help message'
complete -c zj -n "__fish_use_subcommand" -a "(__zj_sessions)"

# Subcommand arguments (2nd token)
complete -c zj -n "__fish_seen_subcommand_from attach a; and __fish_is_nth_token 2" -a "(__zj_sessions)"
complete -c zj -n "__fish_seen_subcommand_from up; and __fish_is_nth_token 2" -a "(__zj_sessions)"
complete -c zj -n "__fish_seen_subcommand_from down; and __fish_is_nth_token 2" -a "(__zj_systemd_units)"
complete -c zj -n "__fish_seen_subcommand_from kill rm delete; and __fish_is_nth_token 2" -a "(__zj_zellij_sessions)"
