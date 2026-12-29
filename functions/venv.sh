red="${esc}[38;5;9m"
cyan="${esc}[38;5;14m"
murasaki="${esc}[38;5;135m"
nocolor="${esc}[m"

dollar="${murasaki}"'$'"${nocolor}"

venv () {
    if [ "$1" = '-h' ] || [ "$1" = '--help' ]; then
        echo 'Usage:' >&2
        echo "${dollar} venv   ${cyan}# Deactivate current activated venv; or${nocolor}"
        echo "         ${cyan}# activate .venv, venv, or ~/.venv; or${nocolor}"
        echo "         ${cyan}# create ~/.venv${nocolor}"
        echo ''
        echo "${dollar} venv path       ${cyan}# activate or create venv {path}${nocolor}"
        echo ''
        echo "${dollar} venv pipx/name  ${cyan}# activate venv of pipx package {name}${nocolor}"
        return 1

    elif [ -n "$1" ]; then
        case "$1" in
            pipx/*)
                if ! command -v pipx >/dev/null 2>&1; then
                    echo "command not found: ${red}pipx${nocolor}"
                    return 1
                fi

                PIPX_LOCAL_VENVS="$(pipx environment --value PIPX_LOCAL_VENVS)"
                package_name="${1:5}"
                if [ ! -d "${PIPX_LOCAL_VENVS}/${package_name}" ]; then
                    echo "pipx package not found: ${red}${package_name}${nocolor}"
                    return 1
                fi

                target="${PIPX_LOCAL_VENVS}/${package_name}"
                ;;

            *)
                target="$1"
                ;;
        esac

    elif [ -d '.venv' ]; then
        target='.venv'
    elif [ -d 'venv' ]; then
        target='venv'
    else
        target="${HOME}/.venv"
    fi

    if [ ! -d "${target}" ]; then
        echo "Creating venv [${murasaki}${target}${nocolor}] ..."
        python -m venv "${target}"
        returncode=$?
        if [ $returncode -eq 0 ]; then
            echo "Creating venv [${murasaki}${target}${nocolor}] ... done"
        else
            echo "Creating venv [${murasaki}${target}${nocolor}] ... failed"
            return $returncode
        fi
    fi

    if [ ! -d "${target}" ]; then
        echo "venv not found: ${red}${target}${nocolor}"
        return 1
    fi

    if [ ! -f "${target}/bin/activate" ]; then
        echo "Invalid venv: ${red}${target}${nocolor}"
        echo "${red}${target}/bin/activate${nocolor} does not exist"
        return 1
    fi

    virtual_env="${VIRTUAL_ENV}"
    if [ -n "${virtual_env}" ]; then
        deactivate
        if [ -z "$1" ]; then
            return
        fi
    fi

    if [ "${target}" != "${virtual_env}" ]; then
        source "${target}/bin/activate"
    fi
}
