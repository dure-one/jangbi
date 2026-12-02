# shellcheck shell=bats

load "${MAIN_BASH_IT_DIR?}/test/test_helper.bash"

function local_setup_file() {
    setup_libs "helpers"
    load "${BASH_IT?}/plugins/available/net-randommac.plugin.bash"
}

@test 'plugins net-randommac: check returns status 20 when RUN_NET_RANDOMMAC=0' {
    export RUN_NET_RANDOMMAC=0
    export JB_WANINF="eth0"
    running_status=0

    __net-randommac_check
    assert_equal "$running_status" "20"
}

@test 'plugins net-randommac: check returns status 10 when RUN_NET_RANDOMMAC unset' {
    unset RUN_NET_RANDOMMAC
    export JB_WANINF="eth0"
    running_status=0

    __net-randommac_check
    assert_equal "$running_status" "10"
}

@test 'plugins net-randommac: check returns status 10 when JB_WANINF unset' {
    export RUN_NET_RANDOMMAC=1
    unset JB_WANINF
    running_status=0

    __net-randommac_check
    assert_equal "$running_status" "10"
}
