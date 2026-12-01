# Fish completions for lzj (lazy-zellij)

function __lzj_zellij_sessions
    if type -q zellij
        zellij list-sessions --short --no-formatting 2>/dev/null | string replace -r '$' '\tZellij session'
    end
    return 0
end

function __lzj_systemd_units
    if type -q systemctl
        systemctl --user list-units --type=service --all 'zellij@*' --no-legend --no-pager 2>/dev/null \
            | string match -r 'zellij@([^\s]+)\.service' --groups-only \
            | string replace -r '$' '\tsystemd unit'
    end
    return 0
end

function __lzj_sessions
    __lzj_zellij_sessions
    __lzj_systemd_units
end

function __lzj_layouts
    set -l layout_dir (set -q XDG_CONFIG_HOME; and echo $XDG_CONFIG_HOME; or echo $HOME/.config)/zellij/layouts
    if test -d "$layout_dir"
        for f in "$layout_dir"/*.kdl
            test -f "$f"; or continue
            set -l stem (string replace -r '\.kdl$' '' -- (basename "$f"))
            printf '%s\tCustom layout\n' $stem
        end
    end
    for l in default compact strider disable-status-bar
        printf '%s\tBuilt-in layout\n' $l
    end
end

function __lzj_ssh_hosts
    test -f ~/.ssh/config; or return 0
    for line in (string match -r -i '^\s*Host\s+(.+)' --groups-only < ~/.ssh/config 2>/dev/null)
        for h in (string split -n ' ' -- $line)
            string match -q -r '[*?]' -- $h; and continue
            printf '@%s\tRemote host\n' $h
        end
    end
end

function __lzj_has_remote_host
    set -l tokens (commandline -opc)
    set -e tokens[1]
    for t in $tokens
        string match -q '@*' -- $t; and return 0
    end
    return 1
end

# Disable file completions by default; -l/--layout re-enables path completion
complete -c lzj -f

# Top-level flags, subcommands, sessions, and remote hosts
complete -c lzj -n "__fish_use_subcommand" -s h -l help -d 'Show help message'
complete -c lzj -n "__fish_use_subcommand" -a "ls" -d 'List local sessions and systemd units'
complete -c lzj -n "__fish_use_subcommand" -a "list" -d 'List local sessions and systemd units'
complete -c lzj -n "__fish_use_subcommand" -a "layouts" -d 'List available layouts (built-ins + custom)'
complete -c lzj -n "__fish_use_subcommand" -a "help" -d 'Show help message'
complete -c lzj -n "__fish_use_subcommand" -a "(__lzj_sessions)"
complete -c lzj -n "__fish_use_subcommand" -a "(__lzj_ssh_hosts)"

# Layout flag after session name: lzj <name> -l <layout>
complete -c lzj -n "not __fish_use_subcommand; and not __fish_seen_subcommand_from ls list layouts help; and not __lzj_has_remote_host" \
    -s l -l layout -d 'Layout to apply (built-in, stem, or path)' -r -F -a "(__lzj_layouts)"

# Remote subcommands after @host
complete -c lzj -n "__lzj_has_remote_host; and not __fish_seen_subcommand_from ls list layouts help" -a "ls" -d 'List sessions on remote host'
complete -c lzj -n "__lzj_has_remote_host; and not __fish_seen_subcommand_from ls list layouts help" -a "layouts" -d 'List available layouts on remote host'
complete -c lzj -n "__lzj_has_remote_host; and not __fish_seen_subcommand_from ls list layouts help" -a "help" -d 'Show help on remote host'
