#!/bin/bash
set -o errexit
set -o errtrace
set -o nounset


if command -v gsed >/dev/null
then
    SED=gsed
elif sed --version >/dev/null
then
    SED=sed
else
    echo 'GNU sed is required. If on macOS install `gnu-sed` via brew.' 1>&2
    exit 1
fi


function _change_to_repo_dir {
    cd "${0%/*}/.." >/dev/null
}


function _wipe_and_recreate_docs_dir {
    printf "\e[1m\e[7m %-80s\e[0m\n" 'Wipe and recreate docs/ directory'
    rm -rf docs/*
    cp -a temp_download/* docs/
    touch docs/.nojekyll
    printf 'legaldb.creativecommons.org' > docs/CNAME
    echo
}


function _delete_query_string_files {
    printf "\e[1m\e[7m %-80s\e[0m\n" 'Delete query string files'
    find docs -iname '*\?*' -delete
    echo
}


function _remove_unwanted_html {
    printf "\e[1m\e[7m %-80s\e[0m\n" 'Remove unwanted HTML'
    echo '1. Admin Login link'
    echo '2. Language selector'
    echo '3. Contribute card'
    echo '4. Search and filters'
    # TODO # TODO # TODO # TODO # TODO # TODO # TODO # TODO # TODO # TODO
    echo '5. Case and scholarship entry tags'
    echo '6. FAQ'
    echo '7. Case submission'
    echo '8. Scholarship submission'
    echo '9. Footer newsletter (or fix???)'
    for _file in $(find docs -type f -name '*.html')
    do
        ${SED} \
            -e'/<li>.*\/admin\/.*<\/li>/d' \
            --in-place "${_file}"
        ${SED} \
            -e's#  <!-- Language Dropdown.*</header>#</div>\n    </div>\n  </nav>\n</header>#' \
            -e's#<div class="case-holder">.*<p class="hero-description body-big">#<p class="hero-description body-big">#' \
            -e 's#    <form id="search".*    <div class="margin-vertical-big table-container">#    <div class="margin-vertical-big table-container">#' \
            --null-data --in-place "${_file}"
    done
    echo
}


function _cleanup_plaintext_whitespace {
    printf "\e[1m\e[7m %-80s\e[0m\n" 'Clean-up whitespace in plaintext files'
    # plaintext files with trailing whitespace
    for _file in $(find docs -type f \
        \( -name '*.css' -o -name '*.html' -o -name '*.js' \))
    do
        ${SED} \
            -e's#\s*\+$##' \
            -e'/^$/d' \
            --in-place "${_file}"
    done
    echo
}


function _cleanup_orig_file_backups {
    printf "\e[1m\e[7m %-80s\e[0m\n" 'Clean-up orig file backups'
    find docs -type f -name '*orig' -delete
}


_change_to_repo_dir  # must be called first
_wipe_and_recreate_docs_dir
_delete_query_string_files
_remove_unwanted_html
_cleanup_plaintext_whitespace
_cleanup_orig_file_backups
