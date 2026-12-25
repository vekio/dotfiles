if not status is-interactive
    return
end

function mkcd
    test (count $argv) -eq 1; or return 2
    mkdir -p -- $argv[1]; and cd -- $argv[1]
end

function dotfiles
    command dotfiles $argv; or return $status
    test "$argv[1]" = apply; or return 0

    for arg in $argv[2..]
        switch "$arg"
            case -n --dry-run -n=true --dry-run=true -h --help -h=true --help=true
                return 0
        end
    end

    # Let the rest of the command line finish before replacing the shell.
    function __dotfiles_reload_after_apply --on-event fish_postexec
        functions --erase __dotfiles_reload_after_apply
        exec fish
    end
end
