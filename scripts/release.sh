#!/bin/bash
# Releases an app of this tap: tags the app repo and points its formula at the
# tag through a merged pull request.
#
# Usage: scripts/release.sh <app> <version>    e.g. scripts/release.sh llm-status 0.5.1
#
# The app repo is expected next to this one (../<app>). Both repos must be on
# an unchanged main that matches origin.
set -euo pipefail

if [[ $# -ne 2 ]]; then
	echo "usage: $0 <app> <version>" >&2
	exit 2
fi
app=$1
version=$2
tag="v$version"

if [[ ! $app =~ ^[a-z0-9-]+$ ]]; then
	echo "invalid app name: $app" >&2
	exit 2
fi
if [[ ! $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
	echo "invalid version (want X.Y.Z): $version" >&2
	exit 2
fi

tap_dir=$(cd "$(dirname "$0")/.." && pwd)
app_dir="$tap_dir/../$app"
formula="Formula/$app.rb"

if [[ ! -f "$tap_dir/$formula" ]]; then
	echo "no formula: $tap_dir/$formula" >&2
	exit 1
fi
if [[ ! -d "$app_dir/.git" ]]; then
	echo "no app repo: $app_dir" >&2
	exit 1
fi

# A release must be exactly what origin/main holds, in both repos.
require_synced_main() {
	local dir=$1
	git -C "$dir" fetch --quiet --tags origin
	if [[ $(git -C "$dir" branch --show-current) != main ]]; then
		echo "$dir: not on main" >&2
		exit 1
	fi
	if [[ -n $(git -C "$dir" status --porcelain) ]]; then
		echo "$dir: uncommitted changes" >&2
		exit 1
	fi
	if [[ $(git -C "$dir" rev-parse HEAD) != $(git -C "$dir" rev-parse origin/main) ]]; then
		echo "$dir: main differs from origin/main" >&2
		exit 1
	fi
}
require_synced_main "$app_dir"
require_synced_main "$tap_dir"

if git -C "$app_dir" rev-parse --quiet --verify "refs/tags/$tag" >/dev/null; then
	echo "$app: tag $tag already exists" >&2
	exit 1
fi

git -C "$app_dir" tag "$tag"
git -C "$app_dir" push --quiet origin "$tag"

cd "$tap_dir"
branch="feat/$app-$tag"
git switch --quiet --create "$branch"
sed -i '' -E "s|(tag: \")v[0-9]+\.[0-9]+\.[0-9]+(\")|\1$tag\2|" "$formula"
if git diff --quiet -- "$formula"; then
	echo "$formula: no tag line to update" >&2
	exit 1
fi
title="feat($app): update to $tag"
git commit --quiet --message "$title" -- "$formula"
git push --quiet --set-upstream origin "$branch"
gh pr create --title "$title" --body "Update $app to $tag."
gh pr merge --merge --delete-branch
git switch --quiet main
git pull --quiet --ff-only origin main

echo "$app $tag released; install with: brew update && brew upgrade $app"
