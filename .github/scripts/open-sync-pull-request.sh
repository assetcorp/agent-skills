#!/usr/bin/env bash
set -euo pipefail

readonly SYNC_BRANCH="automation/sync-product-skills"
readonly BASE_BRANCH="main"
readonly SOURCE_BRANCH="main"
readonly SYNC_APP="github-actions"
readonly PULL_REQUEST_TITLE="chore(plugins): sync skills from product repositories"
readonly BOT_NAME="github-actions[bot]"
readonly BOT_EMAIL="41898282+github-actions[bot]@users.noreply.github.com"
readonly SYNCED_SOURCE_PATTERN='^[A-Za-z0-9._-]+/[A-Za-z0-9._-]+@[0-9a-f]{40}$'
readonly CLOSED_PULL_REQUEST_LOOKBACK=100
readonly CONTENT_FINGERPRINT_LABEL="Synced content fingerprint:"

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

stop_as_stale() {
  echo "::notice::$*"
  exit 0
}

fetch_branch_tip() {
  local branch="$1"
  if git fetch --quiet --depth 1 origin "+refs/heads/${branch}:refs/remotes/origin/${branch}" 2>/dev/null; then
    git rev-parse "refs/remotes/origin/${branch}"
  fi
}

check_sources_are_current() {
  local entry repository commit current checked=0
  for entry in ${SYNCED_SOURCES:-}; do
    [[ "$entry" =~ $SYNCED_SOURCE_PATTERN ]] || fail "SYNCED_SOURCES entry '${entry}' is not <owner>/<repository>@<commit>"
    repository="${entry%@*}"
    commit="${entry#*@}"
    current="$(git ls-remote "https://github.com/${repository}.git" "refs/heads/${SOURCE_BRANCH}" |
      awk -F '\t' -v ref="refs/heads/${SOURCE_BRANCH}" '$2 == ref { print $1 }')"
    [[ -n "$current" ]] || fail "Could not read the ${SOURCE_BRANCH} branch of ${repository}"
    [[ "$current" == "$commit" ]] ||
      stop_as_stale "This run synced ${repository}@${commit:0:12}, and ${SOURCE_BRANCH} is now ${current:0:12}, so it changes nothing. The next run syncs again."
    checked=$((checked + 1))
  done
  ((checked > 0)) || fail "SYNCED_SOURCES lists no product repository commits"
}

list_sync_pull_requests() {
  local state="$1" fields="$2" filter="$3"
  gh pr list --app "$SYNC_APP" --base "$BASE_BRANCH" --head "$SYNC_BRANCH" --state "$state" \
    --limit "$CLOSED_PULL_REQUEST_LOOKBACK" --json "isCrossRepository,headRefName,${fields}" \
    --jq "[.[] | select(.isCrossRepository == false and .headRefName == \"${SYNC_BRANCH}\")] | ${filter}"
}

content_fingerprint_in_body() {
  grep -oE "${CONTENT_FINGERPRINT_LABEL} [0-9a-f]{40}" "$1" | head -n 1 | awk '{ print $NF }' || true
}

closed_content_fingerprints() {
  list_sync_pull_requests closed "body,mergedAt" \
    ".[] | select(.mergedAt == null) | .body | scan(\"${CONTENT_FINGERPRINT_LABEL} ([0-9a-f]{40})\") | .[0]"
}

[[ "$(git rev-parse HEAD)" == "$(fetch_branch_tip "$BASE_BRANCH")" ]] ||
  stop_as_stale "This run synced $(git rev-parse --short HEAD), which is not the tip of ${BASE_BRANCH}, so it changes nothing. The next run on ${BASE_BRANCH} syncs again."
check_sources_are_current

existing_number="$(list_sync_pull_requests open number '.[0].number // empty')"

if [[ ! -s "$patch_file" ]]; then
  if [[ -n "$existing_number" ]]; then
    gh pr edit "$existing_number" --body "The plugins on ${BASE_BRANCH} match the product repositories."
    gh pr close "$existing_number" --delete-branch \
      --comment "The plugins on ${BASE_BRANCH} match the product repositories, so this sync is no longer needed."
    echo "Closed pull request #${existing_number}"
  else
    echo "Plugins match the product repositories"
  fi
  exit 0
fi

[[ -s "$body_file" ]] || fail "${body_file} is missing or empty"
content_fingerprint="$(content_fingerprint_in_body "$body_file")"
[[ -n "$content_fingerprint" ]] || fail "${body_file} records no synced content fingerprint"

closed_fingerprints=""
if [[ -z "$existing_number" ]]; then
  closed_fingerprints="$(closed_content_fingerprints)"
fi
if [[ -n "$closed_fingerprints" ]] && grep -qxF -- "$content_fingerprint" <<<"$closed_fingerprints"; then
  echo "A maintainer closed the pull request for this skill content, so it stays closed until a copied file changes upstream"
  exit 0
fi

git switch --quiet -C "$SYNC_BRANCH"
git apply --index --binary "$patch_file"

outside_plugins="$(git diff --cached --no-renames --name-only | grep -v '^plugins/' || true)"
[[ -z "$outside_plugins" ]] || fail "The sync patch changes files outside plugins/: ${outside_plugins//$'\n'/, }"
git diff --cached --quiet && fail "The sync patch applies no change"

git -c user.name="$BOT_NAME" -c user.email="$BOT_EMAIL" commit --quiet --no-verify -m "$PULL_REQUEST_TITLE"

sync_branch_tip="$(fetch_branch_tip "$SYNC_BRANCH")"
if [[ -n "$sync_branch_tip" && "$(git rev-parse 'HEAD^{tree}')" == "$(git rev-parse "${sync_branch_tip}^{tree}")" ]]; then
  echo "${SYNC_BRANCH} already holds these changes"
else
  git push --quiet --force origin "HEAD:refs/heads/${SYNC_BRANCH}"
  echo "Pushed ${SYNC_BRANCH}"
fi

if [[ -n "$existing_number" ]]; then
  gh pr edit "$existing_number" --title "$PULL_REQUEST_TITLE" --body-file "$body_file"
  echo "Updated pull request #${existing_number}"
else
  gh pr create --base "$BASE_BRANCH" --head "$SYNC_BRANCH" --title "$PULL_REQUEST_TITLE" --body-file "$body_file"
fi
