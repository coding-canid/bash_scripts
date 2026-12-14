
#!/usr/bin/env bash
#
# rename_spaces.sh - replace all spaces in filenames with underscores
#
# Usage:
#   ./rename_spaces.sh [-n] [-r] [directory]
#
#   -n   dry run: show what would be renamed, change nothing
#   -r   recursive: also rename inside subdirectories
#   directory defaults to the current directory
#
# Examples:
#   ./rename_spaces.sh -n ~/Downloads     # preview
#   ./rename_spaces.sh ~/Downloads        # do it
#   ./rename_spaces.sh -r .               # whole tree
 
set -euo pipefail
 
usage() {
  echo "Usage: $0 [-n] [-r] [directory]" >&2
  exit 1
}
 
dry_run=false
recursive=false
 
while getopts ":nrh" opt; do
  case "$opt" in
    n) dry_run=true ;;
    r) recursive=true ;;
    *) usage ;;
  esac
done
shift $((OPTIND - 1))
 
dir="${1:-.}"
[[ -d "$dir" ]] || { echo "Error: '$dir' is not a directory" >&2; exit 1; }
 
# -depth makes find list a folder's contents before the folder itself,
# so renaming a parent never breaks the paths of its children.
depth_args=(-mindepth 1 -maxdepth 1)
$recursive && depth_args=(-mindepth 1)
 
renamed=0
skipped=0
 
while IFS= read -r -d '' path; do
  parent="$(dirname "$path")"
  name="$(basename "$path")"
  new_name="${name// /_}"          # replace every space with _
  new_path="$parent/$new_name"
 
  if [[ -e "$new_path" ]]; then
    echo "SKIP  '$path' -> '$new_name' already exists"
    skipped=$((skipped + 1))
    continue
  fi
 
  if $dry_run; then
    echo "WOULD '$path' -> '$new_name'"
  else
    mv -- "$path" "$new_path"
    echo "MOVED '$path' -> '$new_name'"
  fi
  renamed=$((renamed + 1))
done < <(find "$dir" "${depth_args[@]}" -depth -name '* *' -print0)
 
if $dry_run; then
  echo "Dry run: $renamed would be renamed, $skipped skipped."
else
  echo "Done: $renamed renamed, $skipped skipped."
fi
