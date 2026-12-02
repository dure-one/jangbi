# shellcheck shell=bats

load "${MAIN_BASH_IT_DIR?}/test/test_helper.bash"

function local_setup_file() {
    setup_libs "helpers"
    load "${BASH_IT?}/plugins/available/os-minmon.plugin.bash"
}

@test 'plugins os-minmon: check returns status 20 when RUN_OS_MINMON=0' {
    export RUN_OS_MINMON=0
    running_status=0

    __os-minmon_check
    assert_equal "$running_status" "20"
}

@test 'plugins os-minmon: check returns status 10 when RUN_OS_MINMON unset' {
    unset RUN_OS_MINMON
    running_status=0

    __os-minmon_check
    assert_equal "$running_status" "10"
}

@test 'plugins os-minmon: check is silent in check mode (no log_check_ok output)' {
    export RUN_OS_MINMON=1
    export JANGBI_OPERATION_MODE="check"
    export BASH_IT_LOG_LEVEL=4
    running_status=0

    # Capture stdout — log_check_ok should produce no output in check mode
    output=$(__os-minmon_check 2>&1)
    # Only error/warning lines should appear; "Checking" line must not
    refute_output --partial "Checking"
}
