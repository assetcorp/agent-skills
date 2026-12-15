#!/usr/bin/env bash
set -euo pipefail

readonly SYNC_BRANCH="automation/sync-product-skills"
readonly BASE_BRANCH="main"
readonly PULL_REQUEST_TITLE="chore(plugins): sync skills from product repositories"
readonly BOT_NAME="github-actions[bot]"
readonly BOT_EMAIL="41898282+github-actions[bot]@users.noreply.github.com"

readonly changes_dir="${1:?usage: open-sync-pull-request.sh <changes-dir>}"
readonly patch_file="${changes_dir}/changes.patch"
readonly body_file="${changes_dir}/pull-request-body.md"

repository_root="$(git rev-parse --show-toplevel)"
readonly repository_root
cd "$repository_root"

fail() {
  echo "::error::$*" >&2
  exit 1
}

open_pull_request_number() {
  gh pr list --base "$BASE_BRANCH" --head "$SYNC_BRANCH" --state open --json number --jq '.[0].number // empty'
}

remote_branch_tree() {
  if git fetch --quiet --depth 1 origin "refs/heads/${SYNC_BRANCH}:refs/remotes/origin/${SYNC_BRANCH}" 2>/dev/null; then
    git rev-parse "refs/remotes/origin/${SYNC_BRANCH}^{tree}"
  fi
}

existing_number="$(open_pull_request_number)"

if [[ ! -s "$patch_file" ]]; then
  if [[ -n "$existing_number" ]]; then
    gh pr close "$existing_number" --delete-branch \
      --comment "The plugins on ${BASE_BRANCH} match the product repositories, so this sync is no longer needed."
    echo "Closed pull request #${existing_number}"
  else
    echo "Plugins match the product repositories"
  fi
  exit 0
fi

[[ -s "$body_file" ]] || fail "${body_file} is missing or empty"

git switch --quiet -C "$SYNC_BRANCH"
git apply --index --binary "$patch_file"

outside_plugins="$(git diff --cached --name-only | grep -v '^plugins/' || true)"
[[ -z "$outside_plugins" ]] || fail "The sync patch changes files outside plugins/: ${outside_plugins//$'\n'/, }"
git diff --cached --quiet && fail "The sync patch applies no change"

git -c user.name="$BOT_NAME" -c user.email="$BOT_EMAIL" commit --quiet --no-verify -m "$PULL_REQUEST_TITLE"

if [[ "$(git rev-parse 'HEAD^{tree}')" != "$(remote_branch_tree)" ]]; then
  git push --quiet --force origin "HEAD:refs/heads/${SYNC_BRANCH}"
  echo "Pushed ${SYNC_BRANCH}"
else
  echo "${SYNC_BRANCH} already holds these changes"
fi

if [[ -n "$existing_number" ]]; then
  gh pr edit "$existing_number" --title "$PULL_REQUEST_TITLE" --body-file "$body_file"
  echo "Updated pull request #${existing_number}"
else
  gh pr create --base "$BASE_BRANCH" --head "$SYNC_BRANCH" --title "$PULL_REQUEST_TITLE" --body-file "$body_file"
fi
