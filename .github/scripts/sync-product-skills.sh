#!/usr/bin/env bash
set -euo pipefail

readonly SOURCE_BRANCH="main"
readonly MAX_FETCH_ATTEMPTS=3
readonly FETCH_RETRY_BASE_SECONDS=10
readonly SAFE_PATH_PATTERN='^[A-Za-z0-9._-]+(/[A-Za-z0-9._-]+)*$'
readonly REGULAR_FILE_MODE="100644"
readonly EXECUTABLE_FILE_MODE="100755"
readonly VERSION_PATTERN='^(0|[1-9][0-9]{0,8})\.(0|[1-9][0-9]{0,8})\.(0|[1-9][0-9]{0,8})$'
readonly MAX_VERSION_PART=999999999

repository_root="$(git rev-parse --show-toplevel)"
readonly repository_root
readonly output_dir="${1:?usage: sync-product-skills.sh <output-dir>}"

work_dir="$(mktemp -d)"
readonly work_dir
trap 'rm -rf "$work_dir"' EXIT

changed_plugins=0
summary_lines=()
synced_sources=()
content_lines=()

fail() {
  echo "::error::$*" >&2
  exit 1
}

fetch_source() {
  local repository="$1" destination="$2" attempt
  for ((attempt = 1; attempt <= MAX_FETCH_ATTEMPTS; attempt++)); do
    if git clone --quiet --depth 1 --branch "$SOURCE_BRANCH" --filter=blob:none --no-checkout \
      "https://github.com/${repository}.git" "$destination"; then
      return 0
    fi
    rm -rf "$destination"
    if ((attempt < MAX_FETCH_ATTEMPTS)); then
      sleep $((attempt * FETCH_RETRY_BASE_SECONDS))
    fi
  done
  fail "Could not fetch ${repository} after ${MAX_FETCH_ATTEMPTS} attempts"
}

check_safe_path() {
  local path="$1" segment
  local -a segments
  [[ "$path" =~ $SAFE_PATH_PATTERN ]] || fail "Refusing path with unsupported characters: ${path}"
  IFS='/' read -r -a segments <<<"$path"
  for segment in "${segments[@]}"; do
    if [[ "$segment" == "." || "$segment" == ".." || "$segment" == *. ]]; then
      fail "Refusing path with a dot segment or a trailing dot: ${path}"
    fi
    if [[ "$segment" == .git* ]]; then
      fail "Refusing Git control file ${path}, because it changes which files Git and the plugin directory read"
    fi
  done
}

list_tree() {
  local source="$1" listing="$2"
  shift 2
  git -C "$source" ls-tree -r -z --full-tree HEAD -- "$@" >"$listing"
}

export_listed_files() {
  local source="$1" listing="$2" strip_prefix="$3" destination="$4"
  local record metadata path mode type object relative exported=0
  while IFS= read -r -d '' record; do
    metadata="${record%%$'\t'*}"
    path="${record#*$'\t'}"
    read -r mode type object <<<"$metadata"
    check_safe_path "$path"
    if [[ "$type" != "blob" || ("$mode" != "$REGULAR_FILE_MODE" && "$mode" != "$EXECUTABLE_FILE_MODE") ]]; then
      fail "Refusing ${path}: only regular files can be copied, found mode ${mode} (${type})"
    fi
    relative="${path#"$strip_prefix"}"
    mkdir -p "${destination}/$(dirname "$relative")"
    git -C "$source" cat-file blob "$object" >"${destination}/${relative}"
    if [[ "$mode" == "$EXECUTABLE_FILE_MODE" ]]; then
      chmod 755 "${destination}/${relative}"
    fi
    exported=$((exported + 1))
  done <"$listing"
  echo "$exported"
}

bump_patch_version() {
  local manifest="$1" current next
  current="$(jq -r '.version // empty' "$manifest")"
  if [[ ! "$current" =~ $VERSION_PATTERN ]]; then
    fail "${manifest} has version '${current}', expected MAJOR.MINOR.PATCH with up to nine digits in each part and no leading zeros"
  fi
  if ((BASH_REMATCH[3] >= MAX_VERSION_PART)); then
    fail "${manifest} has patch version ${BASH_REMATCH[3]}, which can't go higher; raise the minor version by hand"
  fi
  next="${BASH_REMATCH[1]}.${BASH_REMATCH[2]}.$((BASH_REMATCH[3] + 1))"
  jq --indent 2 --arg version "$next" '.version = $version' "$manifest" >"${work_dir}/manifest.json"
  cat "${work_dir}/manifest.json" >"$manifest"
  echo "$current $next"
}

sync_plugin() {
  local plugin="$1" repository="$2" skill_path="$3"
  local plugin_dir="${repository_root}/plugins/${plugin}"
  local source="${work_dir}/${plugin}-source"
  local staging="${work_dir}/${plugin}-staging"
  local skill_name listing exported source_commit versions

  skill_name="$(basename "$skill_path")"
  [[ -f "${plugin_dir}/.claude-plugin/plugin.json" ]] || fail "${plugin_dir} has no .claude-plugin/plugin.json"

  fetch_source "$repository" "$source"
  source_commit="$(git -C "$source" rev-parse HEAD)"
  synced_sources+=("${repository}@${source_commit}")

  listing="${work_dir}/${plugin}-skill.list"
  list_tree "$source" "$listing" "$skill_path"
  exported="$(export_listed_files "$source" "$listing" "${skill_path}/" "${staging}/skills/${skill_name}")"
  ((exported > 0)) || fail "${repository}@${source_commit} has no files under ${skill_path}"
  [[ -f "${staging}/skills/${skill_name}/SKILL.md" ]] || fail "${repository}@${source_commit} has no ${skill_path}/SKILL.md"

  listing="${work_dir}/${plugin}-legal.list"
  list_tree "$source" "$listing" LICENSE NOTICE
  export_listed_files "$source" "$listing" "" "$staging" >/dev/null
  [[ -f "${staging}/LICENSE" ]] || fail "${repository}@${source_commit} has no LICENSE"

  rm -rf "${plugin_dir:?}/skills" "${plugin_dir}/LICENSE" "${plugin_dir}/NOTICE"
  cp -R "${staging}/." "${plugin_dir}/"

  if [[ -z "$(git -C "$repository_root" status --porcelain --untracked-files=all --ignored=matching -- "plugins/${plugin}")" ]]; then
    echo "${plugin}: matches ${repository}@${source_commit}"
    return 0
  fi

  versions="$(bump_patch_version "${plugin_dir}/.claude-plugin/plugin.json")"
  changed_plugins=$((changed_plugins + 1))
  content_lines+=("${plugin} $(git -C "$source" rev-parse "HEAD:${skill_path}") $(git -C "$source" rev-parse HEAD:LICENSE) $(git -C "$source" rev-parse --verify --quiet HEAD:NOTICE || echo none)")
  summary_lines+=("- \`${plugin}\` ${versions% *} to ${versions#* }, from [${repository}@${source_commit:0:12}](https://github.com/${repository}/tree/${source_commit}/${skill_path})")
  echo "${plugin}: synced from ${repository}@${source_commit}, version ${versions% *} to ${versions#* }"
}

write_outputs() {
  mkdir -p "$output_dir"
  local changed="false"
  if ((changed_plugins > 0)); then
    changed="true"
    git -C "$repository_root" add --all --force -- plugins
    git -C "$repository_root" diff --cached --binary -- plugins >"${output_dir}/changes.patch"
    git -C "$repository_root" reset --quiet -- plugins
    {
      echo "Copies each plugin's skill, its LICENSE, and its NOTICE where one exists from the \`${SOURCE_BRANCH}\` branch of its product repository and raises the plugin's patch version."
      echo
      printf '%s\n' "${summary_lines[@]}"
      echo
      echo "Synced content fingerprint: $(printf '%s\n' "${content_lines[@]}" | LC_ALL=C sort | git hash-object --stdin)"
    } >"${output_dir}/pull-request-body.md"
  fi
  if [[ -n "${GITHUB_OUTPUT:-}" ]]; then
    echo "changed=${changed}" >>"$GITHUB_OUTPUT"
    echo "sources=${synced_sources[*]}" >>"$GITHUB_OUTPUT"
  fi
}

sync_plugin narsil assetcorp/narsil skills/narsil
sync_plugin sirannon assetcorp/sirannon-db skills/sirannon
sync_plugin uhttp assetcorp/uhttp skills/uhttp
"${repository_root}/.github/scripts/validate-plugins.sh"
write_outputs
