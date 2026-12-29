#!/usr/bin/env bash
# Starts the server, installing NeoForge on the first run.
# Usage: start.sh [server arguments], such as --port 25570
# Needs Java 21+, curl or wget, and sha256sum or shasum.

set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

RED="\033[31m"
BLUE="\033[34m"
RESET="\033[0m"

__msg_print() {
    printf '%b[%s] %s%b\n' "$1" "$2" "$3" "$RESET"
}

msg_info() {
    __msg_print "$BLUE" "INFO" "$1"
}
msg_error() {
    __msg_print "$RED" "ERROR" "$1" >&2
}

if ! command -v java > /dev/null 2>&1; then
    msg_error "Java is not installed, please install Java 21+ to run the server."
    exit 1
fi

# Handles both "21.0.x" and legacy "1.8.0_x" version strings.
java_version=$(java -version 2>&1 | sed -n 's/.*version "\([^"]*\)".*/\1/p' | head -n 1 || true)
java_major=${java_version%%.*}
if [[ "${java_major}" == "1" ]]; then
    java_major=${java_version#1.}
    java_major=${java_major%%.*}
fi
java_major=${java_major%%[!0-9]*}
if [[ -z "${java_major}" ]] || ((java_major < 21)); then
    msg_error "Java 21+ is required, found '${java_version:-unknown}'."
    exit 1
fi

NEOFORGE_VERSION="21.1.268"
NEOFORGE_INSTALLER_SHA256="6e9da1f350ab34b303ebdec2d446389bd176632d84b61f7ba52eb5a80086c8ff"
NEOFORGE_INSTALLER="neoforge-${NEOFORGE_VERSION}-installer.jar"
NEOFORGE_URL="https://maven.neoforged.net/releases/net/neoforged/neoforge/${NEOFORGE_VERSION}/${NEOFORGE_INSTALLER}"
NEOFORGE_ARGS="libraries/net/neoforged/neoforge/${NEOFORGE_VERSION}/unix_args.txt"
# The installer writes unix_args.txt early, so only this file proves it finished.
NEOFORGE_INSTALLED="${NEOFORGE_ARGS%/*}/.installed"

sha256_of() {
    if command -v sha256sum > /dev/null 2>&1; then
        sha256sum -- "$1" | cut -d ' ' -f 1
    elif command -v shasum > /dev/null 2>&1; then
        shasum -a 256 -- "$1" | cut -d ' ' -f 1
    else
        msg_error "Neither sha256sum nor shasum installed."
        exit 1
    fi
}

download_installer() {
    tmp=$(mktemp "${NEOFORGE_INSTALLER}.XXXXXX")
    trap 'rm -f -- "${tmp:-}"' EXIT
    if command -v curl > /dev/null 2>&1; then
        msg_info "curl: Downloading neoforge installer."
        curl -fsSL --retry 3 --connect-timeout 15 --speed-limit 1 --speed-time 30 -o "$tmp" "${NEOFORGE_URL}" ||
            { msg_error "curl: Failed to download neoforge installer"; exit 1; }
    elif command -v wget > /dev/null 2>&1; then
        msg_info "wget: Downloading neoforge installer."
        wget -q --tries=3 --timeout=15 -O "$tmp" "${NEOFORGE_URL}" ||
            { msg_error "wget: Failed to download neoforge installer"; exit 1; }
    else
        msg_error "Neither curl nor wget installed."
        exit 1
    fi
    mv -- "$tmp" "${NEOFORGE_INSTALLER}"
}

if [[ ! -f "${NEOFORGE_INSTALLED}" ]]; then
    if [[ ! -f "${NEOFORGE_INSTALLER}" ]]; then
        msg_info "Missing neoforge installer, downloading..."
        download_installer
    fi

    installer_sha256=$(sha256_of "${NEOFORGE_INSTALLER}")
    if [[ "${installer_sha256}" != "${NEOFORGE_INSTALLER_SHA256}" ]]; then
        rm -f -- "${NEOFORGE_INSTALLER}"
        msg_error "Checksum mismatch for ${NEOFORGE_INSTALLER}, deleted it."
        exit 1
    fi

    msg_info "Installing neoforge ${NEOFORGE_VERSION}..."
    if ! java -jar "${NEOFORGE_INSTALLER}" --installServer > installer.log 2>&1; then
        msg_error "Failed to install neoforge, last lines of installer.log:"
        tail -n 20 installer.log >&2
        exit 1
    fi

    rm -f -- run.sh run.bat
    touch -- "${NEOFORGE_INSTALLED}"
fi

if ! grep -qiE '^eula=true[[:space:]]*$' eula.txt 2> /dev/null; then
    [[ -f eula.txt ]] || echo "eula=false" > eula.txt
    msg_error "Read https://aka.ms/MinecraftEULA and set eula=true in eula.txt to start the server."
    exit 1
fi

exec java "@user_jvm_args.txt" "@${NEOFORGE_ARGS}" nogui "$@"
