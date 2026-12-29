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

See [Keys and performance](https://github.com/evictedcucumber/create-adventured/blob/main/docs/playing.md) for the key bindings and settings for slower computers.

### Server

Needs Java 21+. Download the server files from the [Modrinth page](https://modrinth.com/modpack/create-adventured), then:

1. Run `start.sh`, or `start.ps1` on Windows. On first run it downloads and installs NeoForge, then stops.
2. Set the server RAM in `user_jvm_args.txt` (default `-Xms6G -Xmx6G`). As a rule of thumb, keep 6 GB for up to about 5 players and use 8 to 10 GB for more. Set both values the same, and leave at least 2 GB free for the system.
3. Read the [Minecraft EULA](https://aka.ms/MinecraftEULA), set `eula=true` in `eula.txt`, and run the script again.

If Windows says running scripts is disabled or the script isn't signed, open PowerShell in the server folder and allow it for that window only:

```powershell
Unblock-File .\start.ps1
Set-ExecutionPolicy -Scope Process RemoteSigned
.\start.ps1
```

The whitelist is on by default, so add each player with `whitelist add <name>` in the server console. For a public server, set `white-list=false` in `server.properties`. Flight is allowed by default (`allow-flight=true`) because mods with flight or jetpacks would otherwise get players kicked.
