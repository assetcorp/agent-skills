#!/usr/bin/env bash
set -euo pipefail

readonly MARKETPLACE_FILE=".claude-plugin/marketplace.json"
readonly PLUGIN_SOURCE_PATTERN='^\./plugins/[A-Za-z0-9._-]+$'
readonly SEMVER_PATTERN='^[0-9]+\.[0-9]+\.[0-9]+$'
readonly MIN_README_WORDS=40
readonly MAX_PLUGIN_FILES=512
readonly MAX_UNINSPECTED_FILE_BYTES=$((256 * 1024))
readonly MAX_FILE_BYTES=$((5 * 1024 * 1024))
readonly SAFE_NAME_PATTERN='^[A-Za-z0-9._-]+$'
readonly WINDOWS_DEVICE_NAME_PATTERN='^(con|prn|aux|nul|com[0-9]|lpt[0-9])(\..*)?$'
readonly SYSTEM_FILE_PATTERN='^(\.ds_store|thumbs\.db|desktop\.ini|__macosx)$'
readonly IMAGE_OR_FONT_PATTERN='\.(png|jpe?g|gif|webp|svg|woff2?|ttf|otf)$'
readonly LFS_POINTER_PREFIX="version https://git-lfs.github.com/spec/v1"

repository_root="$(git rev-parse --show-toplevel)"
readonly repository_root
cd "$repository_root"

problems=0

report() {
  echo "::error file=$1::$2" >&2
  problems=$((problems + 1))
}

to_lower() {
  printf '%s' "$1" | tr '[:upper:]' '[:lower:]'
}

count_readme_words() {
  awk '/^[[:space:]]*(```|~~~)/ { in_code = !in_code; next } !in_code { words += NF } END { print words + 0 }' "$1"
}

check_manifest() {
  local plugin="$1" plugin_dir="$2" manifest="$2/.claude-plugin/plugin.json"
  if [[ ! -f "$manifest" ]]; then
    report "$manifest" "missing plugin manifest"
    return
  fi
  if ! jq -e 'type == "object"' "$manifest" >/dev/null 2>&1; then
    report "$manifest" "plugin manifest is not a JSON object"
    return
  fi
  [[ "$(jq -r '.name // empty' "$manifest")" == "$plugin" ]] || report "$manifest" "name must be '${plugin}', the marketplace entry name"
  [[ "$(jq -r '.version // empty' "$manifest")" =~ $SEMVER_PATTERN ]] || report "$manifest" "version must be MAJOR.MINOR.PATCH"
  local field
  for field in description author.name license homepage documentationUrl; do
    [[ -n "$(jq -r --arg field "$field" 'getpath($field | split(".")) // empty | strings' "$manifest")" ]] ||
      report "$manifest" "missing ${field}"
  done
}

check_entry_name() {
  local path="$1" name lowered
  name="$(basename "$path")"
  lowered="$(to_lower "$name")"
  [[ "$name" =~ $SAFE_NAME_PATTERN ]] || report "$path" "name uses characters other than letters, digits, dots, hyphens, and underscores"
  [[ "$name" != *. ]] || report "$path" "name ends with a dot"
  [[ ! "$lowered" =~ $WINDOWS_DEVICE_NAME_PATTERN ]] || report "$path" "name is a Windows device name"
  [[ ! "$lowered" =~ $SYSTEM_FILE_PATTERN ]] || report "$path" "macOS or Windows system file"
}

check_file() {
  local path="$1" size
  size="$(wc -c <"$path" | tr -d '[:space:]')"
  if ((size >= MAX_FILE_BYTES)); then
    report "$path" "file is 5 MiB or larger"
  elif [[ ! "$(to_lower "$path")" =~ $IMAGE_OR_FONT_PATTERN ]] && ((size >= MAX_UNINSPECTED_FILE_BYTES)); then
    report "$path" "file other than an image or font is 256 KiB or larger"
  fi
  if head -c "${#LFS_POINTER_PREFIX}" "$path" | grep -qxF -- "$LFS_POINTER_PREFIX"; then
    report "$path" "file is a Git LFS pointer"
  fi
}

check_plugin_files() {
  local plugin_dir="$1" path file_count=0 duplicates
  while IFS= read -r -d '' path; do
    check_entry_name "$path"
    if [[ -L "$path" ]]; then
      report "$path" "symbolic link"
    elif [[ -f "$path" ]]; then
      file_count=$((file_count + 1))
      check_file "$path"
    elif [[ ! -d "$path" ]]; then
      report "$path" "neither a regular file nor a folder"
    fi
  done < <(find "$plugin_dir" -mindepth 1 -print0)
  ((file_count <= MAX_PLUGIN_FILES)) || report "$plugin_dir" "${file_count} files, more than ${MAX_PLUGIN_FILES}"
  duplicates="$(find "$plugin_dir" -mindepth 1 | tr '[:upper:]' '[:lower:]' | sort | uniq -d)"
  [[ -z "$duplicates" ]] || report "$plugin_dir" "paths that differ only by capitalization: ${duplicates//$'\n'/, }"
}

check_plugin() {
  local plugin="$1" source="$2" plugin_dir words
  if [[ ! "$source" =~ $PLUGIN_SOURCE_PATTERN ]]; then
    report "$MARKETPLACE_FILE" "plugin '${plugin}' source '${source}' must be ./plugins/<folder>"
    return
  fi
  plugin_dir="${source#./}"
  [[ "$(basename "$plugin_dir")" == "$plugin" ]] || report "$MARKETPLACE_FILE" "plugin '${plugin}' must live in plugins/${plugin}"
  if [[ ! -d "$plugin_dir" ]]; then
    report "$MARKETPLACE_FILE" "plugin '${plugin}' folder ${plugin_dir} does not exist"
    return
  fi
  check_manifest "$plugin" "$plugin_dir"
  claude plugin validate --strict --profile directory "$plugin_dir" || report "$plugin_dir" "claude plugin validate failed"
  [[ -f "${plugin_dir}/LICENSE" ]] || report "$plugin_dir" "missing LICENSE"
  if [[ -f "${plugin_dir}/README.md" ]]; then
    words="$(count_readme_words "${plugin_dir}/README.md")"
    ((words >= MIN_README_WORDS)) || report "${plugin_dir}/README.md" "${words} words outside code blocks, fewer than ${MIN_README_WORDS}"
  else
    report "$plugin_dir" "missing README.md"
  fi
  check_plugin_files "$plugin_dir"
}

claude plugin validate --strict . || report "$MARKETPLACE_FILE" "claude plugin validate failed for the marketplace"

entries="$(jq -r '.plugins[] | [.name, (.source | if type == "string" then . else "non-relative source" end)] | @tsv' "$MARKETPLACE_FILE")"
[[ -n "$entries" ]] || report "$MARKETPLACE_FILE" "marketplace lists no plugins"

while IFS=$'\t' read -r plugin source; do
  [[ -n "$plugin" ]] || continue
  check_plugin "$plugin" "$source"
done <<<"$entries"

if ((problems > 0)); then
  echo "${problems} problem(s) found" >&2
  exit 1
fi
echo "Marketplace and plugins pass every check"
