set shell := ["bash", "-euo", "pipefail", "-c"]

# List recipes
default:
    @just --list

# Write MODS.md and serverconfig/MODS.md
modslist:
    packwiz list --save --only main
    packwiz list --save --only main --side server

# Write CHANGELOG.md and serverconfig/CHANGELOG.md
changelog:
    packwiz changelog --save

# Check that every resource pack options.txt names is one the pack ships
check-packs:
    #!/usr/bin/env bash
    set -euo pipefail
    export LC_ALL=C
    named=$(grep -E '^(resourcePacks|incompatibleResourcePacks):' configureddefaults/options.txt | grep -oE '"file/[^"]+"' | sed 's|^"file/||; s|"$||' | sort -u)
    shipped=$(sed -n 's/^filename = "\(.*\)"$/\1/p' resourcepacks/*.pw.toml | sort -u)
    missing=$(comm -23 <(printf '%s\n' "$named") <(printf '%s\n' "$shipped"))
    if [[ -n "$missing" ]]; then
        printf 'Not shipped, but named in options.txt:\n%s\n' "$missing" >&2
        exit 1
    fi

# Check the resource packs, refresh the lists and changelogs, then export the client, server, and Bisect Hosting packs
export: check-packs modslist changelog
    packwiz mr export
    packwiz mr export --server
    packwiz mr export --bisect
