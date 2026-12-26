# NES Metroid: passwords that run as code

Some passwords in NES Metroid (US version) end up being run by the CPU as a program. From power-on, using only controller input and an unmodified game, that lets you:

- jump straight to the credits
- load and play new games inside Metroid

| Credits warp | Glow Worm | Night Swarm |
|---|---|---|
| ![Credits warp](gifs/credits_warp.gif) | ![Glow Worm](gifs/glow_worm.gif) | ![Night Swarm](gifs/night_swarm.gif) |

Glow Worm (a snake game) and Night Swarm (a space shooter) are original games written for this. Typing and loading are sped up in the GIFs, and a bot is playing.

## Passwords

| What it does | Password |
|---|---|
| Credits warp | `zY37s8 Kb37Ml 88V4JB p0mG23` |
| Game loader | `w7KFfH I479sQ QS259I 1knD3n` |

Typing them in isn't enough. The setup also has to be exact:

1. Put the cursor on the `8` key, with the typing position on the 20th character.
2. Press Start for 3 frames, starting on the right frame.
3. Controller 1: hold Up + A.
4. Controller 2: hold Down + B for 3 frames, then hold Right + Up + Select + B.

## How it works

1. The password includes a start area. There are 5 real ones, and the game never checks for a bad number. These passwords use 15.
2. That sends the game to `$EF20`, the middle of its room-drawing loop, with null pointers.
3. The loop copies zero page over the stack. That includes `$14` and `$15`, the buttons held on controllers 1 and 2.
4. The next RTS goes wherever the held buttons say. Up + A is `$88` and Right + Up + Select + B is `$69`, so it returns to `$6989`.
5. The decoded password is stored from `$6988`, so the CPU is now running it.

**Credits warp:** the password calls the game's own ending, repairs the bank setting and the frame interrupt, and returns to the main loop.

**Game loader:** the games go in through the controllers in three steps.

1. The password reads controller 1 once per frame and stores each byte right after itself.
2. That builds an 18-byte loader at `$699A`. It combines both controllers (XOR), so any byte can be sent without pressing opposite directions. It fills `$69AC` to `$6AA9`.
3. A small loader in that block fills `$7000` and up, then starts the game.

Loading runs at one byte per frame, about 60 bytes a second. Glow Worm takes about 17 seconds and Night Swarm about 26.

## Controls

- **Glow Worm:** d-pad to steer, Start to begin
- **Night Swarm:** left and right to move, A to shoot, Start to begin

## Playing the movies

The files in `movies/` are for FCEUX. You need your own copy of the game, which isn't included. The movies were made with Metroid (USA), .nes file MD5 `d77c8053168da14b360bf5caeccc5964`.

## Building the games

Each game is one assembly file plus a small Python 3 build script with nothing to install:

```
python games/glow_worm/build.py
python games/night_swarm/build.py
```

The `.bin` it writes is the data sent through the controllers after the 18-byte loader.

## Limits

- Works in FCEUX and in BizHawk's NES core. Not tested on a real NES.
- The timing is too tight to do by hand, and loading a game changes buttons on both controllers every frame.
- Some graphics in the credits are garbled. That's a side effect of the glitch.

## Related work

FinleyTegu's [nes-rambo-ace](https://github.com/FinleyTegu/nes-rambo-ace) is an earlier password exploit of the same kind, in Rambo for the NES. If you know of an earlier one in Metroid, please open an issue.

Not affiliated with or endorsed by Nintendo.
