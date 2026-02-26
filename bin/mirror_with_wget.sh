#!/bin/bash
set -o errtrace
set -o nounset

# shellcheck disable=SC2154
trap '_es=${?};
    printf "${0}: line ${LINENO}: \"${BASH_COMMAND}\"";
    printf " exited with a status of ${_es}\n";
    exit ${_es}' ERR

# https://en.wikipedia.org/wiki/ANSI_escape_code
E0="$(printf "\e[0m")"        # reset
E30="$(printf "\e[30m")"      # black foreground
E107="$(printf "\e[107m")"    # bright white background


#### FUNCTIONS ################################################################


function _change_to_repo_dir {
    cd "${0%/*}/.." >/dev/null || exit
}


function _print_header() {
    # Print 80 character wide black on white heading with time
    printf "${E30}${E107}# %-69s$(date '+%T') ${E0}\n" "${@}"
}


function _prep {
    _print_header 'Preparing to download directory'
    if [[ -d wget_mirror ]]
    then
        # Remove modified HTML files to prevent issues with --continue
        find wget_mirror -name '*.html' -delete
        mv wget_mirror legaldb.creativecommons.org
    fi
}


function _mirror {
    _print_header 'Mirroring LegalDB website'
    # Note: the --mirror option is equivalent to:
    #   --recursive
    #   --timestamping
    #   --level=inf
    #   --no-remove-listing
    wget \
        --adjust-extension \
        --backup-converted \
        --continue \
        --convert-links \
        --execute robots=off \
        --exclude-directories=/admin,/cases/submit,/en/cases/submit,/en/scholarship/submit,/scholarship/submit,/static/admin \
        --mirror \
        --no-cookies \
        --no-parent \
        --page-requisites \
        'https://legaldb.creativecommons.org/'
        #--reject 'xmlrpc.php*,wlwmanifest.xml' \
    echo
}


function _cleanup {
    _print_header 'Performing clean-up on mirror'
    if [[ -d legaldb.creativecommons.org ]]
    then
        mv legaldb.creativecommons.org wget_mirror
    else
        exit
    fi
    # Remove any empty directories
    find wget_mirror -type d -empty -delete
    echo 'Final size:'
    du -sh wget_mirror
    echo
}


#### MAIN #####################################################################


_change_to_repo_dir  # must be called first
_prep
_mirror
_cleanup
