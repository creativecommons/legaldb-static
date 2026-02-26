#!/bin/bash
set -o errexit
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

if command -v gsed >/dev/null
then
    SED='gsed'
elif sed --version >/dev/null
then
    SED='sed'
else
    # shellcheck disable=SC2016
    echo 'GNU sed is required. If on macOS install `gnu-sed` via brew.' 1>&2
    exit 1
fi


#### FUNCTIONS ################################################################


function _change_to_repo_dir {
    cd "${0%/*}/.." >/dev/null || exit
}


function _print_header() {
    # Print 80 character wide black on white heading with time
    printf "${E30}${E107}# %-69s$(date '+%T') ${E0}\n" "${@}"
}


function _wipe_and_recreate_docs_dir {
    _print_header 'Wipe and recreate docs/ directory'
    rm -rf docs/*
    cp -a wget_mirror/* docs/
    touch docs/.nojekyll
    printf 'legaldb.creativecommons.org' > docs/CNAME
    echo
}


function _delete_orig_file_backups {
    printf "\e[1m\e[7m %-80s\e[0m\n" 'Clean-up orig file backups'
    find docs -type f -name '*orig' -delete
}


function _delete_query_string_files {
    _print_header 'Delete query string files'
    find docs -iname '*\?*' -delete
    echo
}


function _delete_javascript_files {
    _print_header 'Delete JavaScript files'
    find docs -iname '*.js' -delete
    echo
}


function _modify_html {
    _print_header 'Modify HTML'
    echo '1. Admin Login link'
    echo '2. Header: remove Language selector'
    echo '3. Footer: remove Twitter'
    echo '4. Footer: remove broken Newletter signup'
    echo '5. Home: remove Contribute'
    echo '6. Case and Scholarship listings: remove Contribute card'
    echo '7. Case and Scholarship listings: remove Search and filters'
    echo '8. Case and Scholarship entries: modify tags'
    echo '9. FAQ: remove Still have questions?'
    # shellcheck disable=SC2044
    for _file in $(find docs -type f -name '*.html')
    do
        ${SED} \
            -e'/<li>.*\/admin\/.*<\/li>/d' \
            --in-place "${_file}"
        ${SED} \
            -e's#  <!-- Language Dropdown.*</header>#</div>\n    </div>\n  </nav>\n</header>#' \
            -e's#<div class="case-holder">.*<p class="hero-description body-big">#<p class="hero-description body-big">#' \
            -e's#<a[^<]*twitter[^<]*<i[^<]*</i[^<]*</a>##' \
            -e's#<div class="subscription.*</form>[^<]*</div>## ' \
            -e's#<section class="contribute">.*</section>##' \
            -e's#    <form id="search".*    <div class="margin-vertical-big table-container">#    <div class="margin-vertical-big table-container">#' \
            -e's#<a[^>]*class="button tag \([^ ]*\) [^"]*">\([^<]*\)</a>#<span class="tag \1 margin-horizontal-small margin-vertical-smaller">\2</span>#g' \
            -e's#<h4>Still[^<]*</h4>[^<]*<b><a[^<]*</a></b>##' \
            --null-data --in-place "${_file}"
    done
    echo
}


function _modify_css {
    _print_header 'Modify CSS'
    echo '1. Convert .button.tag to span.tag (Case and Scholarship entry tags)'
    echo '2. FAQ: Red line-through on entries'
    # shellcheck disable=SC2044
    for _file in $(find docs -type f -name '*.css')
    do
        ${SED} \
            -e's#\.button\.tag{#span.tag{#' \
            -e's#$#.faq__title,.faq__body{text-decoration:red line-through 0.1em;}#' \
            --null-data --in-place "${_file}"
    done
    echo
}


function _cleanup_plaintext_whitespace {
    _print_header 'Clean-up whitespace in plaintext files'
    # plaintext files with trailing whitespace
    # shellcheck disable=SC2044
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


#### MAIN #####################################################################


_change_to_repo_dir  # must be called first
_wipe_and_recreate_docs_dir
_delete_orig_file_backups
_delete_query_string_files
_delete_javascript_files
_modify_html
_modify_css
_cleanup_plaintext_whitespace
