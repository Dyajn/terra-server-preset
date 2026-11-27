# Terra crossplay server preset (Paper 26.3)

A reproducible Paper server with **custom terrain in all three dimensions**, distant-horizon LODs,
proximity voice, graves, sitting, permissions and maintenance mode — assembled from pinned components
with verified hashes.

No world, no jars, no paid content in this repo. `bootstrap.ps1` downloads everything from official
sources; `build-terra.ps1` compiles the one component that has no 26.3 release.

---

## What you get

| Dimension | Generator |
|---|---|
| Overworld | **Origen** (Terra pack) — ~95 biomes, dramatic terrain |
| Nether | **Tartarus** (Terra pack) — lore-heavy nether biomes |
| End | **ReimagEND** (Terra pack) — rings-of-life outer end, custom end cities |

Plus:
- **Voxy / Distant Horizons support** via LOD Server Support — `view-distance 8` looks like 192 chunks
- **Simple Voice Chat** proximity audio
- **BetterStructures** + WorldEdit for hand-built structures (content downloaded separately)
- GravesX (2h expiry), GSit (sit/lay/crawl), PatPat, LuckPerms, Maintenance, AuthMe, SkinsRestorer
- Chunky, pre-installed and ready for pre-generation

## Requirements

- **Windows**, PowerShell 5.1+
- **git** (for the Terra build)
- ~4 GB free disk (JDK 25 ≈ 350 MB, Gradle cache ≈ 1.1 GB, world grows after)
- Java is handled: `bootstrap.ps1` fetches Temurin JDK 25 into `tools\java25`

## Quick start

```powershell
git clone <your-repo-url> my-server
cd my-server

.\bootstrap.ps1                 # JDK 25 + all pinned plugins, hash-verified
.\build-terra.ps1               # builds Terra from master and stages Origen (~5-15 min)
```

Then:

1. Open `server\server.properties` and set **`eula=true`** (you are accepting Mojang's EULA), plus
   `view-distance=8`, `simulation-distance=4`.
2. `.\server\start.bat` — first boot creates `plugins\Terra\` and dumps the bundled packs. Let it finish,
   then `stop`.
3. Do the **metapack step** below, or your overworld will use the stock Overworld pack, not Origen.
4. Start again. New world, all three dimensions custom.

## After first boot — the metapack step

Terra 7 decides which pack owns which dimension via a **metapack**, and metapacks override
`bukkit.yml`. Out of the box it maps `overworld → OVERWORLD`; to use Origen:

1. Extract `server\plugins\Terra\metapacks\default.zip` to a temp folder.
2. In `metapack.yml`, change the overworld line:

   ```yaml
   packs:
     "minecraft:overworld": "ORIGEN:ORIGEN"
     "minecraft:the_nether": "TARTARUS:TARTARUS"
     "minecraft:the_end": "REIMAGEND:REIMAGEND"
   ```

3. Re-zip the *contents* of that folder (so `metapack.yml` sits at the archive root) back to
   `default.zip`.
4. Restart and confirm the log says `Linked config pack "ORIGEN:ORIGEN" to metapack`.

## Tuning

Every dimension exposes documented knobs:

| Pack | File | Notable settings |
|---|---|---|
| Origen | `plugins\Terra\packs\Origen\customization.yml` | `terrain-height` (230 = stock), `elevation-fuzz`, biome/river/canyon spread |
| ReimagEND | inside `packs\ReimagEND.zip` → `customization.yml` | `dragon-island-radius`, `island-flatness`, `outer-end-rings-scale`, `end-city-min` |
| Tartarus | inside `packs\Tartarus.zip` → `options.yml` | `biome-size`, `lava-level`, biome weights |

Three gotchas that cost real debugging time:

1. **Bundled packs must be edited inside their zip.** Extracted folders make Terra re-dump the zips
   from the jar on boot, giving duplicate pack IDs and a failed load. Only Origen (not bundled) is a
   folder.
2. **Meta arithmetic needs braces**: `${meta.yml:top-y} - 1`. Writing `$meta.yml:top-y - 1` makes Terra
   look for a literal key and fails the entire pack.
3. **Terrain changes only affect new chunks.** Delete the dimension folder under
   `world\dimensions\minecraft\` or start a new world.

## Pre-generation

`pregen\` contains an mcgen + Chunky runner with three independent stops (bounded radius, supervisor
deadline, watchdog kill). It refuses to run until you create `pregen\ALLOW-PREGEN.txt`. See
`pregen\README.md`.

## Client side (optional)

Players can join vanilla. Distant terrain needs, on a Fabric client: **Voxy** + **LOD Server Support**
client jar. Voice needs **Simple Voice Chat** client mod. Bedrock via Geyser is *not* preinstalled —
add Geyser + Floodgate if you want crossplay (note: Bedrock clients cannot render LODs).

## Known limitations

- **Terra is a beta built from master.** No 26.3 release exists; this repo builds it. Re-run
  `build-terra.ps1` to update, and expect breakage on upstream changes.
- **Terra packs ship no vanilla structures** — no villages, no strongholds, so no natural End portal;
  no nether fortress either. BetterStructures supplies its own structures. Plan progression accordingly.
- **`seismic ... theUnsafe` error on boot** is benign — JDK 25 hides it, Terra falls back to slower
  reflection.
- **`vanilla-generation` attribute is ignored on Bukkit** — Tartarus/ReimagEND mix-in is skipped.

## Licensing

Scripts, configs and docs: MIT (see `LICENSE`). Third-party components are **not** redistributed —
`manifest.json` pins official URLs and hashes. Read `THIRD-PARTY.md` before adding anything: paid
BetterStructures packs and Stardust Labs packs must never be committed.
