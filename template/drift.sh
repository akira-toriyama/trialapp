#!/bin/bash
# Count the lines in which this template has drifted from the apps in use.
#
#   ./template/drift.sh
#
# The apps are the owner's public repositories, not archived and not forks, that
# have an app.vars and an Info.plist at the root. Each file is compared as a set
# of lines, in which comments, blank lines and indentation do not count and an
# app's name reads as myapp. A line is drift when it is one of these:
#
#   missing  every app has it, and the template does not
#   extra    the template has it, and no app does
#
# So a difference between two apps is never drift, and a change that reaches every
# app is. Extra lines are looked for only in the files that hold no value of one
# app. An app without one of the files is left out for that file.
#
# The last line of the output is "drift: N". Exits 0 when N is 0, and 1 when it is
# not. Exits 2 without that line when it cannot tell: an app could not be read, or
# fewer than two apps have a file.

set -euo pipefail
export LC_ALL=C

owner=akira-toriyama
self=swift-template

fail() {
    printf 'drift.sh: %s\n' "$1" >&2
    exit 2
}

cd "$(dirname "${BASH_SOURCE[0]}")/.."
work="$(mktemp -d "${TMPDIR:-/tmp}/drift.XXXXXX")" || fail "cannot make a temporary folder"
trap 'rm -rf "$work"' EXIT

# Print the path under $1 of the file that this script calls $2, or nothing.
locate() {
    local path found
    case "$2" in
        formula) path='packaging/homebrew/*.rb' ;;
        # An app made from the template keeps it in packaging/ until the tap holds
        # the app's formula.
        update-tap.yml) path='.github/workflows/update-tap.yml packaging/homebrew/update-tap.yml' ;;
        *) path="$2" ;;
    esac
    # shellcheck disable=SC2086 # a list of globs
    for found in $(cd "$1" && printf '%s\n' $path); do
        if [ -f "$1/$found" ]; then
            printf '%s\n' "$1/$found"
            return
        fi
    done
}

# Print the lines of file $2 that are compared. $1 is the app's executable.
lines() {
    exe="$1" perl -ne '
        # The install notes are the text of one app, and end the file.
        last if $ARGV =~ m{/release\.yml$} && /^\s*install-notes:/;
        s/^\s+|\s+$//g;
        next if $_ eq "" || m{^(#|//)};
        s/(\Q$ENV{exe}\E)/$1 eq lc $1 ? "myapp" : $1 eq uc $1 ? "MYAPP" : "Myapp"/gie;
        print "$_\n"' "$2"
}

# Print the three versions in Package.swift $1, the only part of it that is the
# same in every app.
versions() {
    perl -0ne '
        my ($tools) = m{^// *swift-tools-version: *([\d.]+)};
        s{^\s*//.*}{}mg;
        my ($macos) = /\.macOS\(\s*(?:"|\.v)([\d._]+)/;
        my ($sill) = m{/sill(?:\.git)?"[^)]*?"(\d[^"]*)"};
        exit 1 unless $tools && $macos && $sill;
        $macos =~ s/[._]0$//;  # "26.0" and .v26 are the same floor
        print "swift-tools-version $tools\nmacOS $macos\nsill $sill\n"' "$1"
}

# Write the sorted set of the lines of $2, in the tree $1 of app $3, to $4.
extract() {
    local file
    file="$(locate "$1" "$2")"
    [ -n "$file" ] || return 1
    if [ "$2" = Package.swift ]; then
        versions "$file" >"$4.raw" ||
            fail "cannot read the versions of the tools, macOS and sill in the Package.swift of $3"
    else
        lines "$3" "$file" >"$4.raw" || fail "cannot read the $2 of $3"
    fi
    sort -u "$4.raw" >"$4"
}

# shellcheck disable=SC2016 # the variables are GraphQL's
gh api graphql --paginate -f owner="$owner" -f query='
    query($owner: String!, $endCursor: String) {
        repositoryOwner(login: $owner) {
            repositories(first: 100, after: $endCursor, ownerAffiliations: OWNER,
                         privacy: PUBLIC, isFork: false, isArchived: false) {
                pageInfo { hasNextPage endCursor }
                nodes {
                    name
                    vars: object(expression: "HEAD:app.vars") { oid }
                    plist: object(expression: "HEAD:Info.plist") { oid }
                }
            }
        }
    }' --jq '.data.repositoryOwner.repositories.nodes[] | select(.vars and .plist) | .name' \
    >"$work/names" || fail "cannot list the repositories of $owner"

apps=''
while IFS= read -r repo; do
    [ "$repo" != "$self" ] || continue
    mkdir -p "$work/tree/$repo"
    gh api "repos/$owner/$repo/tarball" </dev/null >"$work/tarball" ||
        fail "cannot read $owner/$repo"
    tar -xzf "$work/tarball" -C "$work/tree/$repo" --strip-components 1 ||
        fail "cannot unpack $owner/$repo"
    apps="$apps $repo"
done <"$work/names"
printf 'compared with:%s\n' "${apps:- no app}"

drift=0
report() {
    local line
    while IFS= read -r line; do
        printf '%s  %s  %s\n' "$1" "$2" "$line"
        drift=$((drift + 1))
    done
}

# compare <file> [extra]: look for missing lines, and with "extra" for extra ones.
compare() {
    local repo exe count=0
    extract . "$1" myapp "$work/template" || fail "the template has no $1"
    : >"$work/any"
    for repo in $apps; do
        exe="$(sed -n 's/^EXE="\(.*\)"$/\1/p' "$work/tree/$repo/app.vars")"
        [ -n "$exe" ] || fail "cannot read EXE in the app.vars of $repo"
        if ! extract "$work/tree/$repo" "$1" "$exe" "$work/app"; then
            printf 'left out: %s has no %s\n' "$repo" "$1"
            continue
        fi
        if [ "$count" = 0 ]; then
            cp "$work/app" "$work/all"
        else
            comm -12 "$work/all" "$work/app" >"$work/both"
            mv "$work/both" "$work/all"
        fi
        cat "$work/app" >>"$work/any"
        count=$((count + 1))
    done
    [ "$count" -ge 2 ] || fail "only $count app(s) to compare $1 with"

    comm -23 "$work/all" "$work/template" >"$work/drifted"
    report missing "$1" <"$work/drifted"
    if [ "${2:-}" = extra ]; then
        sort -u "$work/any" | comm -13 - "$work/template" >"$work/drifted"
        # These two are the template's own: the condition that keeps it from
        # releasing, and the commit that GitHub makes in a new copy.
        sed -e /swift-template/d -e '/Initial commit/d' "$work/drifted" >"$work/own"
        report extra "$1" <"$work/own"
    fi
}

compare .github/workflows/build.yml extra
compare .github/workflows/release.yml extra
compare update-tap.yml extra
compare glyph.toml extra
compare LICENSE extra
compare Info.plist
compare .gitignore
compare formula
compare Package.swift

[ "$drift" = 0 ] || printf 'missing: every app has the line, and the template does not. extra: the template has it, and no app does.\n'
printf 'drift: %s\n' "$drift"
[ "$drift" = 0 ]
