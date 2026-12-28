# A local creative session

If you already have the opt-in crush-studio launcher, run
`game run studio` here. This passes the checkout as `TAKIN`. It works
before a build.

Your model, cards and credentials stay local. The launcher in ~/.local/bin
opens a separate workspace. It must preserve `TAKIN` and `TAKIN_STACK`.

For a build from scratch, ask for the source once. Follow [AGENTS.md](AGENTS.md)
and run the requested build separately. A local road build uses
`sh build.sh road FOLDER` where `FOLDER` holds the bare roads. Wait for
`DONE` and inspect out/road/built.txt. A build does not certify the code.

Run `game run studio -- road` or `game run studio -- dist` afterwards.
The adapter checks for the executable and the Slayer entry in built.txt.

Those files can outlive a failed rebuild. Check the build log as well.
The choice affects discovery and local assessment. An installed render
server may have its own pin. Never assume it matches the chosen checkout.

## A first study

Read [DRAWING.md](DRAWING.md). Find one example by subject. In the
creative workspace, copy a scene under a fresh name, including any
relative parts. Avoid overwriting work. For a selected build, inspect
the catalogue and validate a copy before requesting a preview.

    out="$TAKIN/out/$TAKIN_STACK"
    grep -i heron "$TAKIN/scenes/kinds.txt"
    "$out/bin/slayer" assess --help
    SLAYER_CACHE="$out/cache" SLAYER_ASSETS="$out/assets" \
      "$out/bin/slayer" assess scenes/study.yaml --out previews/study.png

If the chosen build lacks an asset or guide, read its own help and
resolve that version mismatch first.

Use the required queue for previews. Keep
the scene, camera and build receipt together. Read
[MAINTAINING.md](MAINTAINING.md)
only when a reusable change has been requested.
