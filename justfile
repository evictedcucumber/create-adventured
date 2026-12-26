set shell := ["bash", "-euo", "pipefail", "-c"]
set positional-arguments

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

# Refresh the lists and changelogs, then export the client, server, and Bisect Hosting packs
export: modslist changelog
    packwiz mr export
    packwiz mr export --server
    packwiz mr export --bisect
