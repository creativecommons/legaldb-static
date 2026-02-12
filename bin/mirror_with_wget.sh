#!/bin/bash
set -o errtrace
set -o nounset


function _change_to_repo_dir {
    cd "${0%/*}/.." >/dev/null
}


function _prep {
    printf "\e[1m\e[7m %-80s\e[0m\n" 'Preparing to download directory'
    if [[ -d temp_download ]]
    then
        # Remove modified HTML files to prevent issues with --continue
        find temp_download -name '*.html' -delete
        mv temp_download legaldb.creativecommons.org
    fi
}


function _mirror {
    printf "\e[1m\e[7m %-80s\e[0m\n" 'Mirroring LegalDB website'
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
    printf "\e[1m\e[7m %-80s\e[0m\n" 'Performing clean-up on mirror'
    if [[ -d legaldb.creativecommons.org ]]
    then
        mv legaldb.creativecommons.org temp_download
    else
        exit
    fi
    # Remove any empty directories
    find temp_download -type d -empty -delete
    echo 'Final size:'
    du -sh temp_download
    echo
}


_change_to_repo_dir  # must be called first
_prep
_mirror
_cleanup
