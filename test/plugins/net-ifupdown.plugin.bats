# shellcheck shell=bats

load "${MAIN_BASH_IT_DIR?}/test/test_helper.bash"

function local_setup_file() {
    setup_libs "helpers"
    load "${BASH_IT?}/plugins/available/net-ifupdown.plugin.bash"
}

# Bug: generate skipped all interfaces with operstate=down — including named WAN/LAN
# interfaces that must be in the file so networking can bring them UP on boot.
@test 'plugins net-ifupdown: generate includes named WAN interface when operstate is down' {
    export PKGNAME="ifupdown"
    export JB_WANINF="eth0"
    export JB_WAN="dhcp"
    export JB_LANINF="" JB_LAN="" JB_WLANINF="" JB_WLAN=""
    export JB_DEPLOY_PATH="${BATS_TEST_TMPDIR}"

    # /sys/class/net/eth0/operstate won't exist in test env → 2>/dev/null → "" → || echo "down"
    cat() {
        if [[ "$1" == "/proc/net/dev" ]]; then
            printf "Inter-|   Receive\n eth0:  0\n"
        else
            command cat "$@"
        fi
    }
    export -f cat

    mkdir -p /tmp/ifupdown
    __net-ifupdown_generate

    run grep "auto eth0" /tmp/ifupdown/interfaces
    assert_success
}

@test 'plugins net-ifupdown: generate includes named LAN interface when operstate is down' {
    export PKGNAME="ifupdown"
    export JB_WANINF=""
    export JB_WAN=""
    export JB_LANINF="eth1"
    export JB_LAN="192.168.79.1/24"
    export JB_WLANINF="" JB_WLAN=""
    export JB_DEPLOY_PATH="${BATS_TEST_TMPDIR}"

    cat() {
        if [[ "$1" == "/proc/net/dev" ]]; then
            printf "Inter-|   Receive\n eth1:  0\n"
        else
            command cat "$@"
        fi
    }
    export -f cat

    mkdir -p /tmp/ifupdown
    __net-ifupdown_generate

    run grep "auto eth1" /tmp/ifupdown/interfaces
    assert_success
}

# After fix, unmatched (unnamed) down interfaces should still be skipped.
@test 'plugins net-ifupdown: generate skips unmatched interface when operstate is down' {
    export PKGNAME="ifupdown"
    export JB_WANINF="eth0"
    export JB_WAN="dhcp"
    export JB_LANINF="" JB_LAN="" JB_WLANINF="" JB_WLAN=""
    export JB_DEPLOY_PATH="${BATS_TEST_TMPDIR}"

    # eth1 is in /proc/net/dev but not assigned to any config var
    cat() {
        if [[ "$1" == "/proc/net/dev" ]]; then
            printf "Inter-|   Receive\n eth0:  0\n eth1:  0\n"
        else
            command cat "$@"
        fi
    }
    export -f cat

    mkdir -p /tmp/ifupdown
    __net-ifupdown_generate

    run grep "auto eth1" /tmp/ifupdown/interfaces
    assert_failure
}

# --- configvalidate tests ---

@test 'plugins net-ifupdown: configvalidate passes when JB_IFUPDOWN set (skip mode)' {
    export JB_IFUPDOWN="auto lo\niface lo inet loopback"
    export JB_WANINF="nonexistent99"
    run __net-ifupdown_configvalidate
    assert_success
}

@test 'plugins net-ifupdown: configvalidate passes when all vars empty' {
    unset JB_IFUPDOWN JB_WANINF JB_LANINF JB_WLANINF JB_WAN JB_LAN JB_WLAN JB_WANGW JB_LANGW JB_WLANGW
    run __net-ifupdown_configvalidate
    assert_success
}

@test 'plugins net-ifupdown: configvalidate fails when JB_WANINF names non-existent interface' {
    unset JB_IFUPDOWN
    export JB_WANINF="nonexistent99"
    run __net-ifupdown_configvalidate
    assert_failure
}

@test 'plugins net-ifupdown: configvalidate passes when JB_WANINF names existing interface (lo)' {
    unset JB_IFUPDOWN
    export JB_WANINF="lo"
    run __net-ifupdown_configvalidate
    assert_success
}

@test 'plugins net-ifupdown: configvalidate fails when JB_WAN is invalid CIDR' {
    unset JB_IFUPDOWN JB_WANINF
    export JB_WAN="notanip"
    run __net-ifupdown_configvalidate
    assert_failure
}

@test 'plugins net-ifupdown: configvalidate fails when JB_WAN has invalid prefix length' {
    unset JB_IFUPDOWN JB_WANINF
    export JB_WAN="192.168.1.1/33"
    run __net-ifupdown_configvalidate
    assert_failure
}

@test 'plugins net-ifupdown: configvalidate passes when JB_WAN is valid CIDR' {
    unset JB_IFUPDOWN JB_WANINF
    export JB_WAN="192.168.3.3/24"
    run __net-ifupdown_configvalidate
    assert_success
}

@test 'plugins net-ifupdown: configvalidate passes when JB_WAN is dhcp' {
    unset JB_IFUPDOWN JB_WANINF
    export JB_WAN="dhcp"
    run __net-ifupdown_configvalidate
    assert_success
}

@test 'plugins net-ifupdown: configvalidate fails when JB_WANGW is invalid IP' {
    unset JB_IFUPDOWN JB_WANINF JB_WAN
    export JB_WANGW="300.1.1.1"
    run __net-ifupdown_configvalidate
    assert_failure
}

@test 'plugins net-ifupdown: configvalidate passes when JB_WANGW is valid IP' {
    unset JB_IFUPDOWN JB_WANINF JB_WAN
    export JB_WANGW="192.168.3.1"
    run __net-ifupdown_configvalidate
    assert_success
}

@test 'plugins net-ifupdown: install stops when configvalidate fails' {
    unset JB_IFUPDOWN
    export JB_WANINF="nonexistent99"
    # stub package manager so install would proceed if not blocked
    apt() { return 0; }
    export -f apt
    run __net-ifupdown_install
    assert_failure
}

# Bug: check set running_status=1 (installed) when networking was active (should stay 0=running).
@test 'plugins net-ifupdown: check returns running_status=0 when networking is active' {
    running_status=0
    export RUN_OS_SYSTEMD=0

    # Mock find so the pkg-file check does not bump running_status to 15
    find() { echo "pkgs/ifupdown.pkgs"; }
    export -f find
    # Mock dpkg so the ifupdown-installed check does not bump running_status to 5
    dpkg() { printf "ii  ifupdown\n"; }
    export -f dpkg
    # Mock systemctl to report networking active
    systemctl() { printf "   Active: active (exited)\n"; }
    export -f systemctl

    __net-ifupdown_check
    assert_equal "$running_status" "0"
}
