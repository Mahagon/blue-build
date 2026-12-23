#!/usr/bin/env bash

gfixup() {
  local __commit_hash=${1}
  if [[ -z $__commit_hash ]]; then
    echo "missing commit hash as first parameter"
    return 1
  fi
  git commit --fixup "${__commit_hash}"
  git rebase --autosquash --interactive "${__commit_hash}~1"
}

gmerge() {
  local __branch=${1}
  if [[ -z $__branch ]]; then
    echo "missing branch name as first parameter"
    return 1
  fi
  git checkout main
  git fetch
  git pull
  git merge --ff-only "${__branch}"
  read -r -p "Do you want to push the changes? (y/n): " REPLY
  if [[ $REPLY =~ ^[Yy]$ ]]; then
    git pull -f
    git push
  fi
}

# Merge a GitHub PR as a fast-forward of its base branch. GitHub's "Rebase and
# merge" can't sign the rewritten commits, so branches that require signed
# commits and linear history reject it. Commits that are already on top of the
# base and verified are pushed as-is (keeps e.g. GitHub's signature on bot
# commits); otherwise the branch is rebased in a temporary worktree and
# re-signed with your key. Runs in a subshell so set -e and traps stay local.
ghmerge() (
  set -euo pipefail
  local pr=${1:-}
  if [[ -z $pr ]]; then
    echo "Usage: ghmerge <pr-url|pr-number>"
    return 1
  fi
  if [[ ! $pr =~ ^[0-9]+$ && ! $pr =~ ^https://github\.com/[^/]+/[^/]+/pull/[0-9]+/?$ ]]; then
    echo "not a PR number or https://github.com/<owner>/<repo>/pull/<n> URL: $pr"
    return 1
  fi

  local repo
  repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner) || {
    echo "run ghmerge inside a clone of the PR's repository"
    return 1
  }
  if [[ $pr =~ ^https://github\.com/([^/]+/[^/]+)/pull/ && ${BASH_REMATCH[1],,} != "${repo,,}" ]]; then
    echo "PR belongs to ${BASH_REMATCH[1]}, but this clone is ${repo}"
    return 1
  fi

  local info number state base head head_sha cross
  info=$(
    gh pr view "$pr" --json number,state,baseRefName,headRefName,headRefOid,isCrossRepository \
      --jq '"\(.number) \(.state) \(.baseRefName) \(.headRefName) \(.headRefOid) \(.isCrossRepository)"'
  )
  read -r number state base head head_sha cross <<<"$info"
  if [[ $state != "OPEN" ]]; then
    echo "PR #${number} is ${state,,}"
    return 1
  fi
  if [[ $cross == "true" ]]; then
    echo "PR #${number} comes from a fork; ghmerge only handles same-repo branches"
    return 1
  fi

  if ! gh pr checks "$number" >/dev/null 2>&1; then
    gh pr checks "$number" || true
    read -r -p "Checks are not all green. Merge anyway? (y/n): " REPLY
    [[ $REPLY =~ ^[Yy]$ ]] || return 1
  fi

  git fetch --quiet origin "$base" "$head"
  local base_sha merge_sha
  base_sha=$(git rev-parse "origin/${base}")
  if [[ $(git rev-parse "origin/${head}") != "$head_sha" ]]; then
    echo "origin/${head} does not match the PR head; push or fetch and retry"
    return 1
  fi

  local unverified
  unverified=$(gh api "repos/${repo}/pulls/${number}/commits" --paginate \
    --jq '.[] | select(.commit.verification.verified | not) | .sha')
  if git merge-base --is-ancestor "$base_sha" "$head_sha" && [[ -z $unverified ]]; then
    merge_sha=$head_sha
    echo "PR #${number} is on top of ${base} and all commits are verified; pushing as-is."
  else
    local worktree
    worktree=$(mktemp -d "${TMPDIR:-/tmp}/ghmerge.XXXXXX")
    trap 'git worktree remove --force "$worktree" 2>/dev/null || true; rm -rf "$worktree"' EXIT
    git worktree add --quiet --detach "$worktree" "$head_sha"
    if ! git -C "$worktree" -c commit.gpgsign=true rebase --quiet "$base_sha"; then
      git -C "$worktree" rebase --abort || true
      echo "rebase onto ${base} has conflicts; resolve them on the branch first"
      return 1
    fi
    merge_sha=$(git -C "$worktree" rev-parse HEAD)
    if git log --format='%G?' "${base_sha}..${merge_sha}" | grep -qv '^[GU]$'; then
      echo "rebased commits are not all signed with a valid key"
      return 1
    fi
  fi

  git log --format='%h %G? %s' "${base_sha}..${merge_sha}"
  read -r -p "Fast-forward ${base} to these commits and push? (y/n): " REPLY
  [[ $REPLY =~ ^[Yy]$ ]] || return 1

  if [[ $merge_sha != "$head_sha" ]]; then
    git push --quiet --force-with-lease="${head}:${head_sha}" origin "${merge_sha}:refs/heads/${head}"
  fi
  git push --quiet origin "${merge_sha}:refs/heads/${base}"

  local i
  for i in {1..10}; do
    [[ $(gh pr view "$number" --json state --jq .state) == "MERGED" ]] && break
    sleep 2
  done
  if [[ $(gh pr view "$number" --json state --jq .state) == "MERGED" ]]; then
    git push --quiet origin --delete "$head" 2>/dev/null || true
    echo "PR #${number} merged into ${base}"
  else
    echo "pushed ${base}, but GitHub has not marked PR #${number} as merged yet"
  fi
)

gr() {
  local __branch=${1:-origin/main}
  git fetch
  git rebase "${@:2}" "${__branch}"
}

gc() {
  local __message=${1}
  if [[ -z $__message ]]; then
    echo "missing commit message as first parameter"
    return 1
  fi
  git commit --signoff "${@:2}" --message "${__message}"
}

gm() {
  if ! command -v claude >/dev/null; then
    echo "claude is not installed"
    return 1
  fi
  if git diff --cached --quiet; then
    echo "no staged changes"
    return 1
  fi

  local __message
  __message=$(
    git diff --cached | claude -p --effort low --output-format text --no-session-persistence \
      --disallowedTools "Bash,Edit,Write" -- \
      "Write a git commit message for this staged diff. Output only the message: a short subject line (max 72 chars), optionally a blank line and 1-2 sentence body focusing on why. No markdown, no quotes, no code fences."
  ) || return 1

  if [[ -z $__message ]]; then
    echo "failed to generate commit message"
    return 1
  fi

  git commit --signoff "${@}" --message "${__message}"
}

alias gca='git commit --signoff --amend'

gu() {
  local __amount=${1:-1}
  if ! [[ "$__amount" =~ ^[0-9]+$ ]]; then
    echo "Usage: gu [number_of_commits]"
    return 1
  fi
  git reset "${@:2}" --soft "HEAD~${__amount}"
}

alias gaa="git add ."
alias gau="git add -u"

grelease() {
  local kind="${1}"
  local name="${2}"
  local version="${3}"

  if [[ -z $kind || -z $name || -z $version ]]; then
    echo "Usage: grelease [image|chart] <name> <version>"
    return 1
  fi

  if [[ $kind != "image" && $kind != "chart" ]]; then
    echo "Error: kind must be 'image' or 'chart'"
    return 1
  fi

  local tag="release/${kind}/${name}/${version}"

  if git rev-parse "$tag" &>/dev/null; then
    read -r -p "Tag '$tag' already exists. Force overwrite? (y/n): " REPLY
    if [[ $REPLY =~ ^[Yy]$ ]]; then
      git tag -a -f "$tag" -m "Release ${name} version ${version}"
      git push origin "refs/tags/${tag}" --force
    else
      echo "Aborted."
      return 1
    fi
  else
    git tag -a "$tag" -m "Release ${name} version ${version}"
    git push origin "refs/tags/${tag}"
  fi
}

if [[ -n "${BASH_VERSION:-}" ]]; then
  _git_branches() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    local branches
    branches=$(git branch --sort=-committerdate 2>/dev/null | sed 's/^[* ]*//')
    mapfile -t COMPREPLY < <(compgen -W "$branches" -- "$cur")
  }
  complete -F _git_branches gmerge

  _grelease() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    local kind="${COMP_WORDS[1]}"

    case $COMP_CWORD in
      1)
        mapfile -t COMPREPLY < <(compgen -W "image chart" -- "$cur")
        ;;
      2)
        local base_dir
        if [[ $kind == "image" ]]; then
          base_dir="infrastructure/images"
        elif [[ $kind == "chart" ]]; then
          base_dir="infrastructure/charts"
        fi
        if [[ -n $base_dir && -d $base_dir ]]; then
          local names
          names=$(find "$base_dir" -maxdepth 1 -mindepth 1 -type d -printf '%f\n' 2>/dev/null)
          mapfile -t COMPREPLY < <(compgen -W "$names" -- "$cur")
        fi
        ;;
    esac
  }
  complete -F _grelease grelease
fi
