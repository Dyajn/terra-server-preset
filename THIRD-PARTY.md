# Third-party components

This preset **does redistribute** most of its components, which is only legal because of the licences
below. Read this before adding anything.

## Included in this repo

| Component | Version | Licence | Source | State |
|---|---|---|---|---|
| Paper | 26.3 build 263 | GPL-3.0 | papermc.io | unmodified |
| **Geyser** | 2.12.1-b1312 | **MIT** | geysermc.org | unmodified, config set to `auth-type: floodgate` |
| **Floodgate** | 2.2.5-b141 | **MIT** | geysermc.org | unmodified |
| Terra | 7.0.0-BETA+05ddc8b | **MIT** | github.com/PolyhedralDev/Terra | built from `master` |
| Wyck | 4.0.0-837d6ec | GPL-3.0 | modrinth.com/plugin/wyck | unmodified |
| Chunky | 1.5.66 | GPL-3.0 | modrinth.com/plugin/chunky | unmodified |
| LuckPerms | 5.5.71 | MIT | modrinth.com/plugin/luckperms | unmodified |
| Maintenance | 5.1.1 | GPL-3.0 | hangar.papermc.io/kennytv/Maintenance | unmodified |
| AuthMe Reloaded | 6.0.1 | GPL-3.0 | modrinth.com/plugin/authmereloaded | unmodified |
| PacketEvents | 2.14.0 | GPL-3.0 | modrinth.com/plugin/packetevents | unmodified |
| SkinsRestorer | 15.12.6 | GPL-3.0 | modrinth.com/plugin/skinsrestorer | unmodified |
| GravesX | 2026.4.9.3 | GPL-3.0 | modrinth.com/plugin/gravesx | unmodified |
| GSit | 3.8.0 | GPL-3.0 | modrinth.com/plugin/gsit | unmodified |
| PatPat (plugin) | 1.2.5 | LGPL-3.0 | modrinth.com/plugin/patpat | unmodified |
| BetterStructures | 2.7.14 | LGPL-3.0 | modrinth.com/plugin/betterstructures | unmodified, **no content packs** |
| WorldEdit | 7.4.6 | GPL-3.0 | modrinth.com/plugin/worldedit | unmodified |
| LOD Server Support | 0.23.0 | MIT | modrinth.com/plugin/lod-server-support | unmodified |

GPL/LGPL components are conveyed as **unmodified upstream binaries**; corresponding source is at the
links above. No GPL component here has been patched.

## World-generation packs

| Pack | Version | Licence | Authors | State |
|---|---|---|---|---|
| **Origen** | 2.0.0 | **CC-BY-4.0** | Astrash, Sancires, Aureus, Rearth, Belikhun — Terra 7 port by awakcon1234 | **modified** |
| **ReimagEND** | 3.0.0 | **GPL-3.0** | Aureus, RogueShade | **modified** |
| **Tartarus** | 1.0.0 | **GPL-3.0** | Jaddot | **modified** |
| Overworld | 2.0.0 | **CC-BY-4.0** | Astrash, Sancires, Aureus, RogueShade | unmodified; ships inside the Terra jar |

### Attribution (CC-BY-4.0 requires it)

Origen is a fork of the Terra Overworld config pack, ported to Terra 7 by **awakcon1234**
(github.com/awakcon1234/terra-origen) from work by **Rearth** (github.com/Rearth/Origen).
The Overworld pack that ships bundled in Terra is by **Astrash, Sancires and Aureus**
(github.com/PolyhedralDev/TerraOverworldConfig).

### Modifications made by this preset (CC-BY and GPL both require disclosing these)

- **Origen** `customization.yml`: `terrain-height` 100 → 230, `elevation-fuzz` 0.25 → 0.15.
- **ReimagEND** `customization.yml`: `dragon-island-radius` 150 → 320, `island-flatness` 5 → 2,
  `island-scale` 1 → 1.25, `spot-spread` 4050 → 3000, `end-city-min`/`end-gateway-min` 6000 → 2500.
- **ReimagEND** new palette `palettes/end/dragon_island_mix.yml`, applied to the dragon island biome.
- **Tartarus** `options.yml`: `biome-size` 300 → 400, `lava-level` 32 → 22, biome weights rebalanced
  (`SERRATED_MOUNTAINS` 4→2, `TORRID_CRAGS` 4→3, `BASALTIC_DELTAS` 5→7).
- **Metapack** `default.zip`: overworld mapped to `ORIGEN:ORIGEN` instead of `OVERWORLD:OVERWORLD`.

## Deliberately NOT included

| Item | Reason |
|---|---|
| **Simple Voice Chat** | Licence is **All Rights Reserved**. Download it yourself from Modrinth and drop it in `server/plugins/`. |
| AuthMe (enabled) | Shipped in `server/plugins-disabled/`. It forces `/register`, which is wrong on an online-mode server; move it back only if you switch to offline mode. |
| BetterStructures content packs (paid: Adventure, Echoes of the Past, 101 Premium Shrines; and the free ones) | Licensed content, not redistributable. Install via `/bs setup` or the plugin's `imports/` folder. |
| Terralith / Tectonic / Terratonic | Not used by this preset, and Stardust Labs' licence restricts redistribution. |
| Any world data, player data, logs, databases | Not part of a preset — and would leak identifiers. |

## Repo code

Scripts, configuration and documentation: MIT (see `LICENSE`).
