# Create Adventured

A [Create](https://modrinth.com/project/LNytGWDc) inspired modpack with elements of adventuring.

Build factories, lay down railways, and then pack your backpack and head out to explore new structures, loot, and dungeons.

## Features

- **Automation & Engineering** — Create plus a large set of addons for decor, trains, farming, kitchens, and more.
- **Adventuring** — Extra structures, lootable containers, relics, artifacts, and backpacks for the road.
- **Cozy Survival** — Farmer's Delight, seasons, comforts, and handcrafted furniture.
- **Quality of Life** — EMI, Jade, Xaero's maps, inventory tweaks, and more.
- **Performance** — Sodium, Lithium, ModernFix, and friends keep things smooth.

The full mod list with versions is available in [MODS.md](https://github.com/evictedcucumber/create-adventured/blob/main/MODS.md).

## Setup

### Client

Install the pack through the Modrinth App, or import the `.mrpack` from the [Versions](https://modrinth.com/modpack/create-adventured/versions) page into any launcher that supports Modrinth packs.

### Server

Linux and macOS only, with Java 21+. Download the server files from the [Modrinth page](https://modrinth.com/modpack/create-adventured), then:

1. Run `start.sh`. On first run it downloads and installs NeoForge, then stops.
2. Read the [Minecraft EULA](https://aka.ms/MinecraftEULA), set `eula=true` in `eula.txt`, and run `start.sh` again.
3. Set the server RAM in `user_jvm_args.txt` (default `-Xms6G -Xmx6G`).

For a private server, enable the whitelist with `white-list=true` in `server.properties`. Flight is allowed by default (`allow-flight=true`) because mods with flight or jetpacks would otherwise get players kicked.
