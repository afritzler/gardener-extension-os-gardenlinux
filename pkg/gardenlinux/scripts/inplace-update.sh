#!/bin/bash

set -euo pipefail

if command -v gardenlinux-update >/dev/null 2>&1; then
    if [ "$#" -ne 1 ]; then
        echo "Usage: $0 <version>" >&2
        exit 1
    fi

    VERSION=$1
    flags=()

    if [[ -f /etc/gardenlinux/usirepo.conf ]]; then
        REPO=$(< /etc/gardenlinux/usirepo.conf)
        flags=(--repo "$REPO")
    fi

    if gardenlinux-update "${flags[@]}" "$VERSION"; then
        echo "exit status 0: success"
    else
        EXIT_CODE=$?

        case "$EXIT_CODE" in
            1)
                echo "exit status 1: invalid arguments" >&2
                ;;
            2)
                echo "exit status 2: system failure" >&2
                ;;
            3)
                echo "exit status 3: network problems" >&2
                ;;
            *)
                echo "exit status $EXIT_CODE: unknown error" >&2
                ;;
        esac

        exit "$EXIT_CODE"
    fi
fi

echo "Performing system reboot."
reboot