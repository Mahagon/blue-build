# Short git names, same as the bash aliases in /etc/profile.d/git-aliases.sh.
# Abbreviations expand in place, so the full command shows up in history.
if status is-interactive
    abbr -a gc git commit --signoff --message
    abbr -a gca git commit --signoff --amend
    abbr -a gm git ai-commit
    abbr -a gu git uncommit
    abbr -a gr git fetch-rebase
    abbr -a gaa git add .
    abbr -a gau git add -u
end
