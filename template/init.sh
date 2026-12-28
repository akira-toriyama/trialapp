#!/bin/bash
# Turn a fresh copy of this template into a new app, in place: put the app's name
# and description where the placeholders are, format the Swift files again, and
# delete what only the template needs, this script included. The changes are left
# staged, not committed.
#
#   ./template/init.sh [--ignore-template-status] <Name> "<description>"
#
#   <Name>         the bundle's name, such as Halo. In lower case it is the name
#                  of the executable, the formula and the repository.
#   <description>  one line. It becomes the formula's `desc` too, which brew
#                  wants with a capital first letter, no article in front, no
#                  full stop and at most 80 characters.
#
# It first reads the newest finished run of the template's own check on main, and
# changes nothing unless that run succeeded in the last 14 days: a weekly run can
# be missed once, and a schedule that has stopped is noticed.
# --ignore-template-status prints what it read and goes on.
#
# Exits 2 on a wrong argument, and 1 when it stops for any other reason.

set -euo pipefail
# In other locales, [A-Z] can match lower case as well.
export LC_ALL=C

template=akira-toriyama/swift-template
placeholder='Empty macOS app that does nothing yet'
max_age=14

usage='usage: ./template/init.sh [--ignore-template-status] <Name> "<description>"'

fail() {
    printf 'init.sh: %s\n' "$1" >&2
    exit "${2:-1}"
}

# Print the state of the template's check, and return 1 unless a new app may
# start from it.
template_status() {
    local run conclusion age url
    # A pull request from a fork's main counts as a run on main, and has only one
    # of the three jobs.
    if ! run="$(gh run list -R "$template" --workflow template.yml --branch main \
        --status completed --limit 20 --json conclusion,createdAt,event,url --jq '
            map(select(.event != "pull_request"))[0] // empty
            | [.conclusion, ((now - (.createdAt | fromdate)) / 86400 | floor), .url]
            | join(" ")' 2>&1)"; then
        printf 'template check: cannot be read: %s\n' "$run"
        return 1
    fi
    if [ -z "$run" ]; then
        printf 'template check: no finished run on main\n'
        return 1
    fi
    read -r conclusion age url <<<"$run"
    printf 'template check: %s, %s day(s) ago, %s\n' "$conclusion" "$age" "$url"
    [ "$conclusion" = success ] && [ "$age" -le "$max_age" ]
}

main() {
    local ignore=0
    case "${1:-}" in
        -h | --help) printf '%s\n' "$usage"; exit 0 ;;
        --ignore-template-status) ignore=1; shift ;;
    esac
    [ $# -eq 2 ] || fail "$usage" 2
    local name="$1" description="$2"

    [[ "$name" =~ ^[A-Z][A-Za-z0-9]*$ ]] ||
        fail "the name \"$name\" must be a capital letter followed by letters and digits, such as Halo" 2
    local lower upper
    lower="$(printf %s "$name" | tr '[:upper:]' '[:lower:]')"
    upper="$(printf %s "$name" | tr '[:lower:]' '[:upper:]')"
    case "$lower" in
        *myapp* | *swifttemplate*) fail "the name \"$name\" holds a placeholder of the template: choose another" 2 ;;
    esac
    # It is pasted into string literals of Swift and Ruby.
    case "$description" in
        '') fail "the description is empty: $usage" 2 ;;
        *[\"\\\#]* | *$'\n'*) fail 'the description must be one line without ", \ or #' 2 ;;
    esac

    cd "$(dirname "${BASH_SOURCE[0]}")/.."
    [ -z "$(git status --porcelain)" ] ||
        fail 'there are uncommitted changes: commit or stash them first ("git status" lists them)'

    if ! template_status && [ "$ignore" = 0 ]; then
        cat >&2 <<END
init.sh: nothing was changed. Repair $template first, or run its check again:
  gh workflow run template.yml -R $template
To start from it as it is, pass --ignore-template-status.
END
        exit 1
    fi

    git mv -f template/app/README.md template/app/CLAUDE.md .
    git rm -r --quiet template .github/workflows/template.yml
    rm -rf template
    # The condition that keeps the template from releasing, with its comment.
    perl -0pi -e 's/(?:^ *#.*\n)*^ *if: .*swift-template.*\n//m' .github/workflows/release.yml

    local path new
    git ls-files | grep -i myapp | while IFS= read -r path; do
        new="${path//Myapp/$name}"
        new="${new//myapp/$lower}"
        mkdir -p "$(dirname "$new")"
        git mv "$path" "$new"
    done
    # Homebrew derives the class from the file's name, so of the capitals in
    # FooBar it expects only the first: foobar.rb holds the class Foobar.
    class="$(printf %s "$upper" | cut -c1)$(printf %s "$lower" | cut -c2-)" \
        perl -pi -e 's/^class Myapp\b/class $ENV{class}/' "packaging/homebrew/$lower.rb"
    # shellcheck disable=SC2016 # the variables are perl's
    git grep -lzI -i -e myapp -e "$placeholder" |
        name="$name" lower="$lower" upper="$upper" old="$placeholder" new="$description" \
            xargs -0 perl -pi -e '
                s/\Q$ENV{old}\E/$ENV{new}/g;
                s/Myapp/$ENV{name}/g; s/myapp/$ENV{lower}/g; s/MYAPP/$ENV{upper}/g'
    # A long name or description can make a line longer than swift-format allows.
    # Not with --in-place, which cannot save a file in the sandbox of Claude Code.
    local formatted
    git ls-files '*.swift' | while IFS= read -r path; do
        formatted="$(swift format "$path")" ||
            fail "\"swift format\" failed on $path. \"git reset --hard\" undoes this run"
        printf '%s\n' "$formatted" >"$path"
    done

    # Added first: git grep does not see a renamed file that is not in the index.
    git add -A
    local left
    left="$(
        git ls-files | grep -i -e myapp -e 'swift-\{0,1\}template' -e template/ || true
        git grep -n -i -e myapp -e 'swift-\{0,1\}template' -e template/ || true
    )"
    [ -z "$left" ] || fail "these still name the template or its placeholder. Repair $template first; \"git reset --hard\" undoes this run:
$left"

    cat <<END
$name is ready, and its changes are staged. Next:
  swift build && swift test
  git commit -m ':tada:(app)= start $lower from the template'
  git push
The steps after that: https://github.com/$template#make-a-new-app
END
}

# bash reads a script as it runs it, and this one deletes itself: main is read
# whole before it starts, and nothing follows it.
main "$@"
