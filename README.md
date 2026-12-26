# Create Adventured

A [Create](https://modrinth.com/project/LNytGWDc) inspired modpack with elements of adventuring.

## Playing

Install the pack from [Modrinth](https://modrinth.com/modpack/create-adventured). The Modrinth page description lives in [docs/README-modrinth.md](docs/README-modrinth.md).

- Full mod list with versions: [MODS.md](MODS.md)
- Release history: [CHANGELOG.md](CHANGELOG.md)

## Building

Building needs the [`evictedcucumber/packwiz`](https://github.com/evictedcucumber/packwiz) fork, which the dev shell provides. The dev shell supports `x86_64-linux` only. Enter the shell (`nix develop` or `direnv allow`), then run `just export` to export the client and server packs. `just --list` shows the other recipes.

## Contributing

The dev shell installs the git hooks when you enter it.

Use the [issue templates](.github/ISSUE_TEMPLATE) for bug reports, config changes, feature requests, documentation, and packwiz / mod management.

## License

All mods, assets, and other third-party content referenced or distributed by this modpack belong to their respective owners and remain under their original licenses. Nothing in this repository changes or overrides those licenses.

The [LICENSE](LICENSE) (MIT) applies only to the original work in this repository that is specific to the modpack itself, such as the packwiz files (`pack.toml`, `index.toml`, `mods/*.pw.toml`), configuration, scripts, and documentation.
