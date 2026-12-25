# Heap

Godot 4.7.2 game. Every push to `main` builds the iPhone app and sends it to TestFlight, so bundle changes into one push.

## Every build goes past the gross critic

Before pushing any change to the game:

1. Run `GODOT=<godot 4.7.2> tools/gross.sh <scratch folder>` to photograph the six fixed gore scenes.
2. Give the sheet and the version number to the `gross-critic` agent (`.claude/agents/gross-critic.md`). Do not tell it what changed or what you think of it.
3. Tell the user his rating, the change since the last build, and his top fix, whether or not it is flattering.
4. Commit `critic/scores.md` with the build. His rating is advice: it does not block a push unless the user says so.

Changes to `tools/`, `critic/`, `.claude/` or this file alone need no build: put `[skip ci]` in the commit message.

Also run `godot --headless --path . -s src/shots.gd -- time 4`: it must print `sim avg` and no `SCRIPT ERROR`.
