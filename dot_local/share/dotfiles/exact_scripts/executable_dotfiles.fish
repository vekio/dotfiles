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
        '  update   Upgrade the Fedora system and update managed tools' \
        '  prune    Remove explicitly listed software' \
        '  nvidia   Configure the NVIDIA driver and container toolkit' \
        '  pkg dnf|flatpak      Copy package IDs to the clipboard' \
        '  pkg npm [search]     Search and add tools to the pnpm project'
end

function require_commands
    for executable in $argv
        command -q "$executable"; or die "Required command not found: $executable"
    end
end

function dotfiles_root
    if test -n "$DOTFILES_DIR"
        printf '%s\n' "$DOTFILES_DIR"
    else
        require_commands chezmoi
        chezmoi source-path
    end
end

function run_playbook --argument-names action
    set -e argv[1]

    set -l root (dotfiles_root); or return $status
    set -l ansible_dir "$root/ansible"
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
            set -l source_dir (dotfiles_root); or return $status
            info 'Applying dotfiles'
            chezmoi --source "$source_dir" apply $argv
        case install update prune nvidia
            run_playbook "$action" $argv
        case pkg
            set -l script_path (path resolve -- (status filename)); or return 1
            set -l script_dir (path dirname -- "$script_path")
            source "$script_dir/dotfiles-pkg.fish"; or return $status
            dotfiles_pkg $argv
        case '*'
            printf 'Unknown command: %s\n\n' "$action" >&2
            usage >&2
            return 2
    end
end

main $argv
