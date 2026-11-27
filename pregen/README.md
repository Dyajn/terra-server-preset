# Pre-generation (mcgen + Chunky)

**Status: DISABLED on this laptop.** `run-pregen.ps1` refuses to run unless `ALLOW-PREGEN.txt`
exists in this folder. That file is intentionally absent — create it on the real server after
transfer.

## Why

Pre-generating Terra terrain is hours of solid CPU and cannot be interrupted without losing nothing
(progress is resumable, but the machine is unusable meanwhile). It should happen once, on the
9900X, not on a laptop that also has to stay responsive.

## The three stops

A run cannot go on forever, because there are three independent limits:

| Stop | What it does |
|---|---|
| **Radius** | Bounded square. Finite work — the primary stop. |
| **Deadline** | `supervisor.deadline` = now + `MaxHours`, enforced by mcgen itself. |
| **Watchdog** | This script calls `mcgen stop` (pause + flush) at `MaxHours`, then kills if it won't quit. |

`supervisor.restart_on_crash` is set to `false` on purpose — a crash should end the run, not restart it.

## Usage (on the real server)

```powershell
# 1500 blocks first — prove the pipeline, ~0.3-1h
.\run-pregen.ps1 -Radius 1500 -MaxHours 3

# then the real one
.\run-pregen.ps1 -Radius 3000 -MaxHours 6
```

Optional:

```powershell
.\run-pregen.ps1 -Radius 3000 -MaxHours 8 -Dimensions minecraft:overworld,minecraft:the_end -Heap 6G
```

## Before it runs

- **Stop the server.** The script refuses if 25566 or 25575 is listening — mcgen launches its own instance.
- **Chunky must be installed** (it is: `Chunky-Paper-1.5.66.jar`).
- **Java is pinned** to `E:/MINECRAFT/tools/java25/bin/java.exe`. This is not optional: mcgen's
  autodetect finds Java 21 and 24 on this machine, and Paper 26.3 will not start on either.

## Estimates

`mcgen estimate` numbers (vanilla-ish rates):

| Radius | Chunks | Disk | Time |
|---|---|---|---|
| 1500 | 35,156 | 0.1–0.4 GB | 0.2–0.7 h |
| 3000 | 140,625 | 0.5–1.6 GB | 1.0–2.6 h |

Those assume 15–40 chunks/sec. **Terra is far heavier than that** — expect a large multiple of the
"heavy feature stack" figure. Treat the table as a floor, not a forecast.

## Caveat about mcgen on Paper

mcgen's own docs say Fabric/Quilt are tested and Forge/NeoForge "should work". **Paper is not
mentioned at all.** It launches `server_jar` with the given args, so Paper should be fine, but this is
unproven. If `mcgen check` or `run` misbehaves, the fallback is the same operation done manually:
start the server headlessly, and drive Chunky from the console with `chunky radius` / `chunky start`.

## After it finishes

The server stores LODs under `world/lss-lod/`. Once warm, players with Voxy + LOD Server Support see
the full horizon immediately instead of waiting for exploration to build it.
