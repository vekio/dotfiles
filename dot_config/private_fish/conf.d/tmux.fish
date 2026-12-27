status is-interactive; and not set -q TMUX; and command -q tmux; or return

# Leave terminal panes in editors attached to their own shell.
if set -q TERM_PROGRAM
    switch $TERM_PROGRAM
        case vscode zed
            return
    end
end

tmux new-session -A -s main
