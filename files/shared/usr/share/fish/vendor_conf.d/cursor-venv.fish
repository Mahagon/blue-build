# Auto-activate a project .venv in Cursor/VS Code terminals, like
# /etc/profile.d/cursor-venv.sh does for bash.
if status is-interactive; and test "$TERM_PROGRAM" = vscode; and not set -q VIRTUAL_ENV
    if test -f .venv/bin/activate.fish
        source .venv/bin/activate.fish
    else if set -q VSCODE_CWD; and test -f "$VSCODE_CWD/.venv/bin/activate.fish"
        source "$VSCODE_CWD/.venv/bin/activate.fish"
    end
end
