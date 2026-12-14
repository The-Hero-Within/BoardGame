# BoardGame

The board game created with my Dad.

This repository is the shared copy of the game: the rules, the physical pieces, and notes from playing it.

## Folders

- [`rules/rules.md`](rules/rules.md) — how a game is played. The headings are in place. The rules still need to be written down.
- [`components/pieces.md`](components/pieces.md) — the board, cards, tokens, and anything else that sits on the table.
- [`playtests/log.md`](playtests/log.md) — what happened in a real play, and what to change next time.
- [`game/`](game/) — the playable version. The board is a 9 by 9 grid, using the chessboard model in `game/assets/chessboard.glb`. Open that folder in Godot 4.6 and press Play. The current build is the opening: both flags, then spending the starting 10 points.

## This computer and GitHub

The `BoardGame` folder on this Mac is the working copy. [GitHub](https://github.com/The-Hero-Within/BoardGame) is the shared copy. After files change here, a commit records the change and a push sends that record to GitHub.
