# shellcheck shell=bats

load "${MAIN_BASH_IT_DIR?}/test/test_helper.bash"

function local_setup_file() {
    setup_libs "helpers"
    load "${BASH_IT?}/plugins/available/os-systemd.plugin.bash"
}

@test 'plugins os-systemd: pkglist does not include wpasupplicant' {
    run __os-systemd_pkglist
    assert_success
    refute_output --partial "wpasupplicant"
}

@test 'plugins os-systemd: pkglist includes macchanger' {
    run __os-systemd_pkglist
    assert_success
    assert_output --partial "macchanger"
}

@test 'plugins os-systemd: pkglist includes iproute2' {
    run __os-systemd_pkglist
    assert_success
    assert_output --partial "iproute2"
}

@test 'plugins os-systemd: check returns status 10 when RUN_OS_SYSTEMD unset' {
    unset RUN_OS_SYSTEMD
    running_status=0

    __os-systemd_check
    assert_equal "$running_status" "10"
}
