# Maintaining takin

For someone who changes takin. To build slayer, read [AGENTS.md](AGENTS.md). To
change one of the parts, start with that part's own `AGENTS.md` or `README.md`.

## What is in it

| File | What it is |
| --- | --- |
| `parts` | the parts, and the programs that are made from each |
| `versions` | the release of each part that `build.sh dist` takes |
| `build.sh`, `draw.sh` | the two commands |
| `scenes/` | things to copy, each tried with the released slayer |
| `scenes/kinds.txt` | what the released slayer makes, and the card can draw |
| `tools/` | what keeps `versions` and `scenes/kinds.txt` true |

## After a release

`build.sh dist` takes the releases named in [versions](versions), which were built
and tried together. When a part is released, try the newest of them all:

```sh
sh tools/move.sh
```

If everything builds and slayer can say what it makes, it moves `versions` on.
Look at the diff and commit it. If a part does not fit yet, `versions` stays as
it was, and nobody who comes to takin that day finds it broken.

After a new slayer or manufactory, make the list of kinds again. It takes about
ten minutes:

```sh
sh tools/kinds.sh dist
```

Then draw `scenes/first.yaml`, and look at it.

## What each part is

| Part | What it is |
| --- | --- |
| [slayer](https://github.com/slayer-engine/slayer) | the studio: it builds the scene, follows the light and makes the picture |
| [scrith](https://github.com/slayer-engine/scrith) | the fundament: shape, material, physics and light |
| [manufactory](https://github.com/slayer-engine/manufactory) | what makes the things in a scene |
| [assets](https://github.com/slayer-engine/assets) | the prop store: scenes, models and rigs |
| [ninjafilm](https://github.com/slayer-engine/ninjafilm) | film stock and darkroom |
| [omnipositor](https://github.com/slayer-engine/omnipositor) | puts stills together into a film |
| [slash](https://github.com/slayer-engine/slash) | all of it, from a terminal |
| [azazel](https://github.com/slayer-engine/azazel) | the queue, for when everybody wants to draw at once |
| [grissom](https://github.com/slayer-engine/grissom) | the sky as it is seen from the Earth |
| [local-models](https://github.com/slayer-engine/local-models) | small models that can use slayer on your own machine |
| [lustre](https://github.com/slayer-engine/lustre) | what the windows and controls are made of |
| [typography](https://github.com/slayer-engine/typography) | letters |
| [tooling](https://github.com/slayer-engine/tooling) | what the parts' tests are checked with |
