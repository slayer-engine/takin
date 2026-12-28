# Draw with slayer

For someone who has built slayer with `build.sh`, and may not be able to see
the picture. Paths below are for the dist. Say `road` if you built that.

Two things here wait for the next release of slayer, after v0.2.1: drawing warps
on the graphics processor, and the guides to making things well. The road has
both.

## 1. Pick how to make the thing

Go down this list and stop at the first that fits. Copy its example in
[scenes/](scenes/), and change the copy. Never start from an empty file.

| The thing is | Use | Copy |
| --- | --- | --- |
| in the catalogue already | a kind, or a species | `scenes/catalogue.yaml` |
| made of pipes, bodies, handles, wheels | warps, from the next release on | `scenes/warp.yaml` and `scenes/parts/kettle.yaml` |
| carved, lumpy, ruined, or blocky | voxels | `scenes/voxels.yaml` and `scenes/parts/idol.yaml` |
| a plain floor, wall, ball or lamp | a box, a sphere, a sun | any of them |

Do not build a car, a tree or a ship out of boxes and spheres. Look in the
catalogue first.

### The catalogue

Manufactory makes hundreds of things: aircraft, ships, engines, spacecraft,
telescopes, buildings, rooms, furniture, trees, animals.

- [scenes/kinds.txt](scenes/kinds.txt) lists the kinds, whether the graphics
  processor can draw each, and the words that ask for it. Search it:
  `grep -i submarine scenes/kinds.txt`. If a name is not found, try others.
- `out/dist/bin/slayer catalogue list` says in a line what each of them is.
- Trees and other plants go by species, in
  `out/dist/slayer/doc/plant-profile-recipes.md`:
  `{plant: {family: seasonal, species: tectona-grandis}}`.
- Animals: `{animal: {family: bird, species: grey-heron, pose: standing}}`. The
  names are in `out/dist/slayer/doc/animal-profile-recipes.md`.

### Warps

A warp is a smooth solid that follows a line. A thing is a file of named parts,
and a scene asks for it with `{vehicle: {file: parts/kettle.yaml}}`. It is
called vehicle whatever it is.

- `warp-tube` is straight and may taper: a pot, a disc, a lens.
- `warp-sweep` follows a curve and may be hollow: a pipe, a handle, a spout.
- `warp-profile` has flat sides and round corners: a bar, a shell, a foot.
- `warp-wheel` is a whole wheel.

Before you write one, read `out/road/manufactory/assess/fittings_guide.md`. It
says which to use, how thin a part may be, and what each refusal means. There
are guides beside it for rooms, cloth and food.

### Voxels

A carving is a block of small cubes, filled and cut in order. Keep it under 128
cubes each way. In the scene, always write `mesh: true`, or the graphics
processor refuses it. `mesh-smoothing: 0` keeps the cubes, and `1` smooths them.
All the shapes it takes are in `out/dist/slayer/door/voxels-carve.md`.

### Paint

`scenes/painted.yaml` draws another scene in watercolour. Change `kind` for oil,
ink and the others. Paint small things: a wide bare floor comes out striped.
Portals, and painting only part of a picture, are not drawn on the graphics
processor yet. Do not use them.

## 2. Put it in the scene

- Metres. East is right and north is away from the camera, when the camera
  stands south as it does in the examples. Up is up.
- In a scene a place is `[east, north, up]`. In a file of warp parts it is
  `[out, up, along]`. Its front points to minus along, and that is north in the
  scene until you give the thing a `heading`.
- A thing stands on the ground at up 0. The ground box's top must be at 0.
- Every colour, lamp and box needs `source: eye`, which means you chose it.
- Light it with a sun and a sky. Without a sky the shadows are black.

**Will it fit in the picture?** Work it out, since you may not see it. A camera
D metres away, with `wide: 40`, sees 0.73 x D across and 0.41 x D up and down.
With `wide: 30` it is 0.54 x D and 0.30 x D. The middle of that is at `look_at`.

The top of your tallest thing must be lower than `look_at` plus half the height,
and the foot of the lowest higher than `look_at` less half of it.

## 3. Check it, draw it, and leave it where people look

```sh
sh draw.sh dist my-scene.yaml "one line about the picture"
```

It checks first. If the scene is wrong it says where and why, and draws nothing.
Mend that one thing and run it again. Expect to go round a few times.

- It draws on the graphics processor. Never draw with `--renderer cpu`.
- The picture goes in the renders folder, with your line under it, on the page
  of new pictures. **A picture that is not there has not been delivered.** Never
  use `--out`, and never copy it elsewhere instead.
- Name the scene's file for what is in it, with your own name first, such as
  `qwen-teapot.yaml`. The picture takes that name.
- To check without drawing: `out/dist/bin/slayer assess my-scene.yaml
  --renderer gpu-native --refusals`. Plain `assess` says a scene will draw even
  when the graphics processor will refuse a part of it.

## 4. Say what you made

Give the picture's path and what is in it. Say what you could not check. If you
cannot see pictures, say so, and do not say that something shows because you
put it in the file.

## Where everything is

| In `out/dist/` | What it is |
| --- | --- |
| `manufactory/assess/*_guide.md` | how to make things well, for somebody who cannot see (the road, so far) |
| `manufactory/doc/examples/` | a whole car, a dial, a small tree |
| `assets/sets/` | finished scenes: streets, seas, forests, space |
| `slayer/doc/sets.md` | every word a scene may use. Long: search it |
| `slayer/job/README.md` | every word a job may use: films, sound, paint |
