# shellcheck shell=bats

load "${MAIN_BASH_IT_DIR?}/test/test_helper.bash"

function local_setup_file() {
    setup_libs "helpers"
    load "${BASH_IT?}/plugins/available/net-sshd.plugin.bash"
}

@test 'plugins net-sshd: SSHD_PORTS has default set at source time (not inside function)' {
    # Bug: was set inside net-sshd() body, so only available after function call.
    # After fix, SSHD_PORTS must be set when plugin is sourced.
    unset SSHD_PORTS
    # Re-source to trigger top-level initialization
    load "${BASH_IT?}/plugins/available/net-sshd.plugin.bash"
    assert_equal "${SSHD_PORTS}" "LO:22"
}

@test 'plugins net-sshd: SSHD_PORTS env override respected at source time' {
    export SSHD_PORTS="WAN:2222"
    load "${BASH_IT?}/plugins/available/net-sshd.plugin.bash"
    assert_equal "${SSHD_PORTS}" "WAN:2222"
}

@test 'plugins net-sshd: pkglist includes openssh-server' {
    run __net-sshd_pkglist
    assert_success
    assert_output --partial "openssh-server"
}

@test 'plugins net-sshd: check returns status 20 when RUN_NET_SSHD=0' {
    export RUN_NET_SSHD=0
    running_status=0
    __net-sshd_check
    assert_equal "$running_status" "20"
}

@test 'plugins net-sshd: check returns status 20 when RUN_NET_SSHD unset' {
    unset RUN_NET_SSHD
    running_status=0
    __net-sshd_check
    assert_equal "$running_status" "20"
}

@test 'plugins net-sshd: run calls allowedportinf when RUN_NET_IPTABLES=1' {
    export RUN_NET_IPTABLES=1
    export SSHD_PORTS="LO:22"
    systemctl() { return 0; }
    pidof() { echo "1234"; return 0; }
    __net-iptables_nat_ext_both_allowedportinf() { echo "allowedportinf called with: $*"; }
    export -f systemctl pidof __net-iptables_nat_ext_both_allowedportinf

    run __net-sshd_run
    assert_output --partial "allowedportinf called with: LO:22"
}

@test 'plugins net-sshd: run does not call allowedportinf when RUN_NET_IPTABLES=0' {
    export RUN_NET_IPTABLES=0
    export SSHD_PORTS="LO:22"
    systemctl() { return 0; }
    pidof() { echo "1234"; return 0; }
    __net-iptables_nat_ext_both_allowedportinf() { echo "allowedportinf called"; }
    export -f systemctl pidof __net-iptables_nat_ext_both_allowedportinf

    run __net-sshd_run
    refute_output --partial "allowedportinf called"
}
