# Build slayer

You are in takin. It holds no code of its own. It fetches the parts of slayer, a
film studio made of words, and builds them. One command does all of it.

## 1. Choose where the parts come from

| You were asked for | Run |
| --- | --- |
| slayer, the dist, a release, or nothing special | `sh build.sh dist` |
| the newest release of every part, fitting or not | `sh build.sh dist newest` |
| the road, or unreleased work, from GitHub | `sh build.sh road` |
| the road from a folder on this machine | `sh build.sh road FOLDER` |
| one part at a certain version | add `PART=VERSION`, as in `slayer=v0.2.0` |

The dists are public. The roads on GitHub are private and need a login.
The folder you name is the one that holds `scrith-road.git`,
`slayer-road.git` and the others.

## 2. Run it

Run the command from the folder this file is in. The first build takes 3 to
10 minutes. If your tool stops commands after a time, allow 15 minutes. It is
safe to run again: it goes on from what is there.

## 3. Read the last line

- `takin: DONE.` means every part was built, and slayer started, read a job and
  could say what it makes. Go to step 4.
- `takin: STOPPED.` says what went wrong. The line after it, `takin: do this:`,
  says what to do. Do that, then run the same command again.

Stop and tell the person when:

- the same `STOPPED` line comes back a second time;
- it says to report a bug;
- it needs a login or something installed.

Tell them the `STOPPED` line, and the first error in the log it names. Do not
change a file in `out/` to make a build pass.

## 4. Say what you built

Print `out/dist/built.txt`, or `out/road/built.txt`. Each line is a part, its
version and its commit. The programs are in `bin/` beside it. Tell the person
where they are.

## Draw a picture

If you were asked for one, read [DRAWING.md](DRAWING.md) first. It says how to
make things, what exists already, how to check a scene before you draw it, and
where the picture has to go. To see that all is well, on a Mac:

```sh
sh draw.sh dist scenes/first.yaml "a first picture"
```

Say `road` instead if that is what you built.

## If you were asked to change something

To change takin, or one of the parts, read [MAINTAINING.md](MAINTAINING.md)
first. The parts are in `out/dist` and `out/road`, and each has its own
`AGENTS.md` or `README.md`.

## Optional creative workspace

[Studio](STUDIO.md) opens an installed local profile with this checkout.
