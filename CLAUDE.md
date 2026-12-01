# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Purpose and how to help

A learning project: a maze generator and solver in Zig, written by a Zig beginner. The command-line version comes first; a raylib visualization is a stretch goal.

**Act as a tutor, not an author.** The user writes the code.
- Explain the concept, point to the relevant std lib API, and give hints. Escalate from a nudge to pseudocode to a small snippet only when the user is stuck or asks.
- Review the user's code: correctness, idiomatic Zig, memory safety (leaks, use-after-free, missing `errdefer`). Explain *why* something is a problem, not just the fix.
- Don't write whole features or algorithms unprompted. Build plumbing (e.g. `build.zig` changes, `shell.nix`) only when asked, and explain it.
- Suggest tests the user could write before they implement.
- Keep the Progress checklist below up to date as milestones are finished.

## Environment and commands

Everything runs inside `nix-shell` (pinned nixpkgs: Zig 0.16.0, zls 0.16.0, lldb).

```sh
nix-shell                                   # enter the dev shell
zig build                                   # build into zig-out/
zig build run -- --width 20 --height 10 --seed 42
zig build test                              # all tests
zig test src/Maze.zig --test-filter "name"  # one test in one file
zig fmt .                                   # format; `zig fmt --check .` to check only
```

**Zig 0.16 caveat:** the std lib changed a lot in recent releases (the `std.Io` reader/writer interfaces, `ArrayList` now unmanaged by default, `std.Io` for I/O and time). Don't rely on memory of older Zig. Before suggesting a std API, check the real source: `zig env` prints `.std_dir`. Grep there.

## Architecture (planned)

```
src/main.zig          CLI: parse args, wire generator → solver → renderer
src/Maze.zig          grid; each cell stores its 4 walls as bit flags; init/deinit take an allocator
src/generate/*.zig    one maze generator per file
src/solve/*.zig       one solver per file
src/render/ascii.zig  draws the grid (and path) as +--+ / | text
```

Rules that matter for later milestones:
- **Algorithms never print.** Generators and solvers only change or read the `Maze` (and return paths and stats). Rendering is separate.
- **Algorithms can step.** Each one exposes a `step()`-style API (or iterator) as well as run-to-completion. That way the terminal animation (milestone 8) and raylib (stretch) reuse them unchanged.
- **All randomness comes from a seed** (`--seed`), so tests and bug reports can be repeated exactly.
- Generators produce *perfect* mazes: every cell reachable, no loops (passages = cells − 1). Tests should assert this.

## Roadmap

Each milestone lists the Zig ideas it teaches.

0. **Setup.** `zig init` and reading `build.zig`. *Build system, modules.*
1. **Grid** (`Maze.zig`). *Structs, allocators, `defer`/`errdefer`, slices, tests.*
2. **Text drawing.** *Writers, formatting.*
3. **First generator.** Randomized depth-first search with an explicit stack. *`std.Random`, `ArrayList`.*
4. **CLI options.** `--width`, `--height`, `--seed`, `--algo`. *Reading args, error unions, enums.*
5. **First solver.** Breadth-first search for the shortest path, drawn on the maze. *Queues, optionals.*
6. **More generators.** Kruskal's (with union-find) and Prim's. *Tagged unions, interfaces.*
7. **More solvers.** Depth-first search, A* (`std.PriorityQueue`), and wall-following; report cells visited. *Generics, `comptime`.*
8. **Terminal animation.** ANSI escape codes, drawing step by step. *Iterators, timing.*
- **Stretch: raylib.** Add `raylib` (plus its graphics libraries) to `shell.nix`, link it in `build.zig`, and draw the same step-by-step algorithms in a window.

## Progress

- [ ] 0 Setup
- [ ] 1 Grid
- [ ] 2 Text drawing
- [ ] 3 First generator
- [ ] 4 CLI options
- [ ] 5 First solver
- [ ] 6 More generators
- [ ] 7 More solvers
- [ ] 8 Terminal animation
- [ ] Stretch: raylib
