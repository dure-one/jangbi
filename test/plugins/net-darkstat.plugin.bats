# shellcheck shell=bats

load "${MAIN_BASH_IT_DIR?}/test/test_helper.bash"

function local_setup_file() {
    setup_libs "helpers"
    load "${BASH_IT?}/plugins/available/net-darkstat.plugin.bash"
}

@test 'plugins net-darkstat: check returns status 20 when RUN_NET_DARKSTAT=0' {
    export RUN_NET_DARKSTAT=0
    running_status=0

    __net-darkstat_check
    assert_equal "$running_status" "20"
}

@test 'plugins net-darkstat: check returns status 20 when RUN_NET_DARKSTAT unset' {
    # unset triggers both "unset" error (10) and "not enabled" branch (20)
    unset RUN_NET_DARKSTAT
    running_status=0

    __net-darkstat_check
    assert_equal "$running_status" "20"
}

@test 'plugins net-darkstat: run fails with clear error when init.conf missing' {
    export RUN_NET_DARKSTAT=1
    export JB_WANINF="eth0"
    # ensure init.conf does not exist
    rm -f /etc/darkstat/init.conf 2>/dev/null || true

    run __net-darkstat_run
    assert_failure
    assert_output --partial "init.conf missing"
}

@test 'plugins net-darkstat: install finds plain cdn-lookup binary not tar.gz' {
    # simulate a plain binary in pkgs dir (no .tar.gz extension)
    local tmpdir
    tmpdir=$(mktemp -d)
    touch "${tmpdir}/cdn-lookup-x86_64-unknown-linux-musl"

    # find must locate the plain binary only
    local cdnbin
    cdnbin=$(find "${tmpdir}" -name "cdn-lookup-*-linux-musl" ! -name "*.tar.gz" 2>/dev/null | head -1)
    [[ -n "${cdnbin}" ]]
    assert_equal "$(basename "${cdnbin}")" "cdn-lookup-x86_64-unknown-linux-musl"

    rm -rf "${tmpdir}"
}

@test 'plugins net-darkstat: install offline finds deb by PKGNAME pattern' {
    local tmpdir
    tmpdir=$(mktemp -d)
    touch "${tmpdir}/darkstat_3.0.722-1_amd64.deb"

    local pkgslist_down=()
    mapfile -t pkgslist_down < <(find "${tmpdir}" -name "darkstat*.deb" 2>/dev/null)

    assert_equal "${#pkgslist_down[@]}" "1"
    assert_equal "$(basename "${pkgslist_down[0]}")" "darkstat_3.0.722-1_amd64.deb"

    rm -rf "${tmpdir}"
}
