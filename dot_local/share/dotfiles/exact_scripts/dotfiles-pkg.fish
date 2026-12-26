function os_id
    test -r /etc/os-release; or die 'Missing /etc/os-release'

    while read -l line
        set -l field (string split -m 1 = -- "$line")

        if test "$field[1]" = ID
            string trim --chars "'\"" -- "$field[2]"
            return
        end
    end </etc/os-release

    die 'OS ID not found in /etc/os-release'
end

function select_packages --argument-names prompt preview
    fzf \
        --no-height \
        --multi \
        --layout=reverse \
        --border \
        --prompt="$prompt > " \
        --header='Tab: select · Enter: confirm · Esc: cancel' \
        --preview="$preview" \
        --preview-window='down:40%:wrap' \
        --bind='ctrl-k:preview-up,ctrl-j:preview-down' \
        $argv[3..]
end

function copy_package_ids
    set -q argv[1]; or return 0
    printf '%s\n' $argv | wl-copy; or return $status
    info 'Copied package IDs to the clipboard'
end

function pkg_dnf
    test (os_id) = fedora; or die 'The DNF package source is only supported on Fedora'
    info 'Checking DNF repositories'
    dnf makecache; or return 1

    set -l selected (
        dnf --cacheonly --quiet repoquery \
            --available \
            --latest-limit=1 \
            --queryformat '%{name}\n' |
        sort -u |
        select_packages 'Package' 'dnf --cacheonly --quiet info {1} 2>/dev/null'
    )

    copy_package_ids $selected
end

function pkg_flatpak
    set -l selected (
        flatpak remote-ls --system flathub --app --columns=application |
        sort -u |
        select_packages 'Flatpak' 'flatpak remote-info --system flathub {1} 2>/dev/null'
    )

    copy_package_ids $selected
end

function pkg_npm --argument-names project
    set -e argv[1]
    require_commands jq
    test -f "$project/package.json"; or die "Package manifest not found: $project/package.json"

    set -lx DOTFILES_NPM_PROJECT "$project"
    set -l search_command '
        [ "${#FZF_QUERY}" -ge 2 ] || exit 0
        sleep 0.3
        results=$(pnpm12 --dir "$DOTFILES_NPM_PROJECT" search --json -- "$FZF_QUERY") || exit $?
        printf "%s\n" "$results" | jq -r ".[].name"
    '

    set -l selected (
        select_packages 'npm' 'pnpm12 --dir "$DOTFILES_NPM_PROJECT" view -- {1} description version' \
            --with-shell 'sh -c' \
            --disabled \
            --query="$argv" \
            --id-nth=1 \
            --header='Type at least 2 characters · Tab: select · Enter: confirm · Esc: cancel' \
            --bind "start:reload:$search_command" \
            --bind "change:reload:$search_command" </dev/null
    )

    set -q selected[1]; or return 0
    pnpm12 --dir "$project" add --save-exact --lockfile-only -- $selected
end

function dotfiles_pkg --argument-names manager
    switch "$manager"
        case dnf flatpak
            require_commands fzf sort wl-copy "$manager"
            pkg_$manager
        case npm
            require_commands fzf pnpm12
            set -l root (dotfiles_root); or return $status
            pkg_npm "$root/npm" $argv[2..]
        case '*'
            printf 'Usage: dotfiles pkg {dnf|flatpak|npm [search terms]}\n' >&2
            return 2
    end
end
