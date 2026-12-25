#!/usr/bin/env fish

function info
    printf '\033[1;34m==>\033[0m %s\n' "$argv"
end

function die
    printf '\033[1;31mERROR\033[0m %s\n' "$argv" >&2
    exit 1
end

function usage
    printf '%s\n' \
        'Usage: dotfiles <command> [options]' \
        '' \
        'Commands:' \
        '  apply    Apply dotfiles with chezmoi' \
        '  install  Install missing managed software' \
        '  update   Update installed managed software' \
        '  prune    Run the prune playbook when available'
end

function require_commands
    for executable in $argv
        command -q "$executable"; or die "Required command not found: $executable"
    end
end

function run_playbook --argument-names action
    set -e argv[1]

    set -l source_dir (chezmoi source-path); or return 1
    set -l ansible_dir "$source_dir/ansible"
    set -l playbook "playbooks/$action.yml"

    test -f "$ansible_dir/$playbook"; or die "Playbook not available: $ansible_dir/$playbook"
    require_commands ansible-playbook

    cd "$ansible_dir"; or return 1
    info "Running $playbook"
    ansible-playbook "$playbook" $argv
end

function main
    set -l action "$argv[1]"
    if test (count $argv) -gt 0
        set -e argv[1]
    end

    switch "$action"
        case '' -h --help
            usage
        case apply
            require_commands chezmoi
            info 'Applying dotfiles'
            chezmoi apply $argv
        case install update prune
            require_commands chezmoi
            run_playbook "$action" $argv
        case '*'
            printf 'Unknown command: %s\n\n' "$action" >&2
            usage >&2
            return 2
    end
end

main $argv
