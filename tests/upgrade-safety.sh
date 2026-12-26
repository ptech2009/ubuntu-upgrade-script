#!/usr/bin/env bash
# shellcheck disable=SC2034,SC1090,SC2317,SC2329
set -euo pipefail
script="$(cd "$(dirname "$0")"/.. && pwd)/ubuntu-upgrade-script"
work="$(mktemp -d)"
trap 'rm -rf -- "$work"' EXIT
cd "$work"
mkdir -p apt/sources.list.d backup/apt
sed -e '/^main "\$@"/d' -e 's@/etc/apt@./apt@g' -e 's@/etc/needrestart@./needrestart@g' "$script" > defs
(
    BACKUP_DIR="$work/backup"
    LOGFILE="$work/log"
    source ./defs
    trap - ERR
    ALLOW_THIRD_PARTY=no
    echo 'deb https://at.archive.ubuntu.com/ubuntu noble main' > apt/sources.list
    repo=apt/sources.list.d/demo.sources
    printf 'Types: deb\nURIs: https://security.ubuntu.com\nSuites: noble-security\n' > "$repo"
    enforce_repo_policy
    sed -i '/^URIs:/a\ https://foreign.example.org' "$repo"
    if (enforce_repo_policy); then exit 1; fi
    grep -q foreign.example.org backup/apt/third-party-repositories.txt
    sed -i '1iEnabled: no' "$repo"
    enforce_repo_policy
    echo 'deb [arch=amd64] https://packages.example.org/deb noble main' >> apt/sources.list
    if (enforce_repo_policy); then exit 1; fi
    ALLOW_THIRD_PARTY=yes
    enforce_repo_policy
    grep -q packages.example.org backup/apt/third-party-repositories.txt
    ln -s missing apt/sources.list.d/broken.list
    if (enforce_repo_policy); then exit 1; fi
    TARGET_LTS=26.04
    do-release-upgrade(){ echo "$output"; return "$mock_rc"; }
    mock_rc=0
    for release in '26.04' '26.04.1 LTS' '26.04 LTS'; do
        output="New release '$release' available."
        check_upgrade_offer
    done
    output="New release '28.04 LTS' available."
    if (check_upgrade_offer); then exit 1; fi
    mock_rc=1
    output='No new release found'
    if (check_upgrade_offer); then exit 1; fi
    mkdir -p apt/apt.conf.d
    AUTO_CONFIRM=no ASK_REBOOT=yes UNATTENDED_MODE=yes
    command_exists(){ return 1; }
    echo previous > "$TEMP_APT_CONF"
    if (configure_unattended_mode); then exit 1; fi
    cleanup_temp_files
    [[ $(<"$TEMP_APT_CONF") == previous ]]
    unlink "$TEMP_APT_CONF"
    configure_unattended_mode
    [[ $AUTO_CONFIRM == no && $ASK_REBOOT == yes && -s $TEMP_APT_CONF ]]
    cleanup_temp_files
    [[ ! -e $TEMP_APT_CONF && ! -e $TEMP_NEEDRESTART_CONF ]]
    echo other > "$TEMP_APT_CONF"
    cleanup_temp_files
    [[ $(<"$TEMP_APT_CONF") == other ]]
) > "$work/log-test" 2>&1
echo 'PASS source policy, release detection, confirmation flags and configuration cleanup'
