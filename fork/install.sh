#!/usr/bin/env bash
# Installs this fork as `yt-dlp`, on top of the latest official release.
# Run it again to update. See README.md in this directory.
set -euo pipefail

UPSTREAM=https://github.com/yt-dlp/yt-dlp.git

die() {
    echo "ERROR: $*" >&2
    exit 1
}

# Everything runs from a function so that bash has read the whole file before the rebase replaces it
main() {
    cd "$(dirname "$(realpath "${BASH_SOURCE[0]}")")/.."
    local link="${XDG_BIN_HOME:-$HOME/.local/bin}/yt-dlp"
    local target="$PWD/.venv/bin/yt-dlp"
    local backup="$link.official"

    # Check everything that can be checked before changing anything
    python3 -c 'import sys; sys.exit(sys.version_info < (3, 11))' || die 'Python 3.11 or newer is required'
    git symbolic-ref -q HEAD >/dev/null || die 'check out a branch first'
    [[ -z "$(git status --porcelain --untracked-files=no)" ]] || die 'commit or stash your changes first'
    local replace=false
    if [[ "$(readlink "$link" || true)" != "$target" ]]; then
        replace=true
        if [[ -e "$link" || -L "$link" ]] && [[ -e "$backup" || -L "$backup" ]]; then
            die "both $link and $backup exist, remove the one that you do not need"
        fi
    fi

    echo '== Looking for the latest release'
    git fetch --quiet --tags "$UPSTREAM" master
    local release base
    release="$(git tag --list '20[0-9][0-9].*' --sort=-version:refname | head -n 1)"
    [[ -n "$release" ]] || die 'could not find a release'
    # The commits after this one are the changes of this fork
    base="$(git merge-base HEAD FETCH_HEAD)"
    if [[ "$base" == "$(git rev-parse "$release^{commit}")" ]]; then
        echo "Already based on $release"
    else
        echo "== Moving the changes of this fork onto $release"
        if ! git rebase --update-refs --onto "$release" "$base"; then
            git rebase --abort || true
            die "the changes conflict with $release, nothing was changed"
        fi
    fi

    echo '== Installing'
    [[ -x .venv/bin/python ]] || python3 -m venv .venv
    .venv/bin/python -m pip install --quiet --upgrade --editable '.[default]'

    echo '== Testing'
    .venv/bin/python -m unittest --buffer test.test_cookies
    "$target" --version

    if "$replace"; then
        mkdir -p "$(dirname "$link")"
        if [[ -e "$link" || -L "$link" ]]; then
            mv "$link" "$backup"
            echo "Moved the previous yt-dlp to $backup"
        fi
        ln -s "$target" "$link"
    fi

    hash -r
    if [[ "$(command -v yt-dlp || true)" != "$link" ]]; then
        echo "WARNING: \"yt-dlp\" does not run $link, check your PATH" >&2
    fi
    echo "Done, $link runs this fork"
}

main "$@"
exit
