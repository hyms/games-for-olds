# Integration tests

`GameHostLoopSmoke.gd` is the Step 5 headless loop/leak smoke. Run:

```bash
/home/helier/projects/Godot_v4.8-stable_linux.x86_64 --headless --path . -s res://tests/integration/GameHostLoopSmoke.gd
```

It covers menu -> difficulty selector -> game -> pause/resume/exit -> drag
selection -> win -> save -> menu for 20 cycles, checking no residual pause or
config state and stable orphan-node count.
