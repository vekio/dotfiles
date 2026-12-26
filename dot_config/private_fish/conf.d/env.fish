fish_add_path --global "$HOME/.local/bin" "$HOME/bin"

if not set -q DOTFILES_DIR[1]; and command -q chezmoi
    set -l source_dir (chezmoi source-path); and set -gx DOTFILES_DIR "$source_dir"
end

set -gx EDITOR nvim
set -gx VISUAL nvim

if command -q xdg-user-dir
    set -gx XDG_PROJECTS_DIR (xdg-user-dir PROJECTS)
end

set -gx GOPATH "$HOME/.local/share/go"
set -gx GOBIN "$HOME/.local/bin"

if command -q gpgconf
    set -gx SSH_AUTH_SOCK (gpgconf --list-dirs agent-ssh-socket)
end
