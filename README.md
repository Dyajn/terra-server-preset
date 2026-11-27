# Terra crossplay server preset (Paper 26.3)

A complete, ready-to-run Paper server with **custom terrain in all three dimensions**, distant-horizon
LODs, graves, sitting, permissions and maintenance mode. Plugins, world-gen packs and tuned configs are
**included** — download, accept the EULA, run.

| Dimension | Generator | State |
|---|---|---|
| Overworld | **Origen** — ~95 biomes, mountains, rivers, sinkholes | tuned |
| Nether | **Tartarus** — lore-heavy nether biomes, lower lava sea | tuned |
| End | **ReimagEND** — rings-of-life outer end, custom end cities | tuned |

Also wired up: **LOD Server Support** (Voxy distant terrain), **BetterStructures** + WorldEdit,
GravesX (2h graves), GSit (sit/lay/crawl), PatPat, LuckPerms, Maintenance, SkinsRestorer,
Chunky and mcgen for pre-generation.

**Crossplay:** Geyser 2.12.1 + Floodgate are included and configured with `auth-type: floodgate`.
Bedrock players join with only an Xbox account (no Java account required) and appear as `.Name`. Skins
are converted through Floodgate, with SkinsRestorer's Floodgate listener registered. Bedrock clients
**cannot** render Voxy LODs — inherent to the mod, not a config problem.

### Ports

| Port | Protocol | Use |
|---|---|---|
| 25565 | TCP | Java Edition |
| 19132 | **UDP** | Bedrock (Geyser) |
| 24454 | **UDP** | Simple Voice Chat |

All three must be reachable, or the matching feature fails silently.

---

## Run it

1. **Java 25 is required** (Paper 26.3 will not boot on 21 or 24). Easiest:
   ```powershell
   .\bootstrap.ps1      # fetches JDK 25 into tools\ and verifies every bundled jar's hash
   ```
   Or install Temurin 25 yourself; `server\start.bat` falls back to `%JAVA_HOME%` then `PATH`.
2. In `server\server.properties`, set **`eula=true`** — you are accepting Mojang's EULA.
3. `server\start.bat`
4. Join `localhost`. The world generates on first join.

First boot takes ~1–2 minutes: Terra loads four config packs and Paper creates the world.

## What's already configured

- `view-distance=8`, `simulation-distance=4` — the LOD plugin covers the horizon, so this is
  deliberate; do not raise it to "improve" distant terrain.
- **Metapack** (`plugins\Terra\metapacks\default.zip`) maps `overworld → ORIGEN`,
  `the_nether → TARTARUS`, `the_end → REIMAGEND`. Metapacks override `bukkit.yml`; edit the metapack,
  not `bukkit.yml`, to change ownership.
- Tuned pack configs: Origen `terrain-height 230`, ReimagEND `dragon-island-radius 320` plus a custom
  `DRAGON_ISLAND_MIX` palette for the main island, Tartarus `lava-level 22`.
- `plugins\LodServerSupport\lss-server-config.yaml`: 192-chunk LOD radius overworld/end, 64 nether,
  generation concurrency capped at 8/4. **Raise `generation.concurrency` only on strong hardware** —
  it generates terrain on demand.

## Two things you must add yourself (licences)

| Missing | Why | How |
|---|---|---|
| **Simple Voice Chat** | All Rights Reserved — not redistributable | Download `voicechat-bukkit` from Modrinth into `server\plugins\` |
| **BetterStructures content packs** | Licensed/paid content | In-game `/bs setup` (needs a Nightbreak login), or drop zips in `plugins\BetterStructures\imports\` |

Without them the server runs fine — you just have no proximity voice and no extra structures.

**AuthMe is parked in `server/plugins-disabled/`.** It forces `/register`, which is wrong on an
online-mode server; move it back only if you switch to offline mode (and then read the note about
Bedrock skins in offline mode).

## Client side (optional)

Vanilla clients can join. Extras need a Fabric client:

- **Distant terrain**: Voxy + LOD Server Support client jar. Bedrock clients via Geyser can never see
  LODs — that limitation is inherent.
- **Voice**: Simple Voice Chat client mod.

## Offline mode (optional)

The preset ships `online-mode=true`, which is what makes Bedrock skin conversion and Mojang identity
work. If you need players **without Java accounts**, switch deliberately:

```properties
online-mode=false
enforce-secure-profile=false
```

Then:
- Geyser `auth-type` → `offline` (Floodgate must stay installed but goes inert — it requires online-mode).
- Enable **AuthMe** from `server/plugins-disabled/` — without it, anyone can claim any username.
- Expect **no Bedrock skin conversion** and name-derived UUIDs. Do this before launch; switching later
  orphans player data.
- Every player must `/register` *and* be whitelisted.

Cracked **Java** clients cannot join `online-mode=true` — that is enforced authentication, not a bug.
Floodgate only admits **Bedrock** clients.

### Bedrock "Terracotta" / `InitialConnection-149`

Bedrock 26.60+ joins over NetherNet: TCP signaling plus UDP media on the Bedrock port. A successful
server **ping** followed by a failed join is almost always the advertised address. If Geyser logs

```
STUN ... maps this host to <public-ip>:<random-port>, a different port than udp/19132
```

it is advertising a NAT-mapped port players cannot reach. Pin it instead:

```yaml
bedrock:
  signaling:
    advertise-addresses:
      - "<lan-or-public-ip>:19132"
```

Use the LAN IP for local testing; for internet players you must forward **TCP and UDP** 19132 (or use
a playit UDP tunnel) and advertise that address.

## Tuning the terrain

| Pack | File | Notable knobs |
|---|---|---|
| Origen | `server\plugins\Terra\packs\Origen\customization.yml` | `terrain-height` (230 = stock), `elevation-fuzz`, biome/river/canyon spread |
| ReimagEND | inside `packs\ReimagEND.zip` → `customization.yml` | `dragon-island-radius`, `island-flatness`, `outer-end-rings-scale`, `end-city-min` |
| Tartarus | inside `packs\Tartarus.zip` → `options.yml` | `biome-size`, `lava-level`, biome weights |

Three traps, learned the hard way:

1. **Bundled packs must be edited inside their zip.** Extract them and Terra re-dumps the originals from
   the jar on next boot → duplicate pack IDs → load failure. Origen is the exception (not bundled, so a
   folder is correct).
2. **Meta arithmetic needs braces**: `${meta.yml:top-y} - 1`, never `$meta.yml:top-y - 1`.
3. **Terrain changes only affect new chunks.** Delete `world\dimensions\minecraft\<dimension>` or start a
   fresh world.

## Updating Terra

Terra has no released 26.3 build — the jar here was compiled from `master` (PR #559). To update:
`.\build-terra.ps1`. Re-check that Origen still loads; it is the oldest component.

## Pre-generation

`pregen\` runs mcgen + Chunky with three independent stops (bounded radius, supervisor deadline,
watchdog). It refuses to run until you create `pregen\ALLOW-PREGEN.txt`. See `pregen\README.md`.

## Known limitations

- **Terra is a beta built from source.** Expect upstream breakage.
- **No vanilla structures** — Terra packs ship no villages or strongholds, so no natural End portal,
  and Tartarus has no nether fortress. BetterStructures supplies its own structures. Plan progression
  accordingly (or add a structure plugin).
- `seismic ... theUnsafe` on boot is benign (JDK 25 hides it; Terra falls back to slower reflection).
- `vanilla-generation` attribute is ignored on Bukkit, so Tartarus/ReimagEND's vanilla mix-in is skipped.

## Licences

Repo code: MIT (`LICENSE`). Every bundled component is redistributable under its own licence — see
`THIRD-PARTY.md` for the full table, attribution for the CC-BY packs, and the list of modifications.
