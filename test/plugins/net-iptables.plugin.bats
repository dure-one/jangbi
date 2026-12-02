# shellcheck shell=bats

load "${MAIN_BASH_IT_DIR?}/test/test_helper.bash"

function local_setup_file() {
    setup_libs "helpers"
    load "${BASH_IT?}/plugins/available/net-iptables.plugin.bash"
}

@test 'plugins net-iptables: pkglist includes net-tools' {
    run __net-iptables_pkglist
    assert_success
    assert_output --partial "net-tools"
}

@test 'plugins net-iptables: pkglist includes ipset' {
    run __net-iptables_pkglist
    assert_success
    assert_output --partial "ipset"
}

@test 'plugins net-iptables: check returns status 20 when RUN_NET_IPTABLES=0' {
    export RUN_NET_IPTABLES=0
    running_status=0

    __net-iptables_check
    assert_equal "$running_status" "20"
}

@test 'plugins net-iptables: check returns status 20 when RUN_NET_IPTABLES unset' {
    # unset triggers both the "unset" error (would set 10) and the "not enabled" branch (sets 20)
    unset RUN_NET_IPTABLES
    running_status=0

    __net-iptables_check
    assert_equal "$running_status" "20"
}
