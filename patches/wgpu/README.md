# GoGPU (`wgpu`) Metal AS Policy Flags & Raw Native MSL Compute Series

Local patch bundle for reviewing and testing an 8-patch series atop `gogpu/wgpu`
PR #541 (`f624980d7eb8e34a4a0d47fb470eaf0dfa7ac3ae`, base `main`
`f716addf01b064ee8fe0b04ce80ecf38ed691f70`).

## Contents

- `upstream/0001-feat-metal-ray-queries-through-the-public-API.patch`:
  upstream prerequisite (`gogpu/wgpu` PR #541).
- `series/0001`..`0008`: eight focused patches (<750 total changed lines each,
  no `CHANGELOG.md` edits per `CONTRIBUTING.md`):
  1. `feat(metal): map acceleration structure preference flags`
  2. `feat(metal): track buffer slot kinds and map raw MSL reflection`
  3. `feat(metal): compile compute-only raw MSL shader modules`
  4. `feat(metal): add raw MSL compute pipeline reflection and limit getters`
  5. `feat(metal): add InlineBindings layout markers for raw MSL placeholders`
  6. `feat(metal): add DispatchThreads and DispatchThreadgroups for raw MSL`
  7. `feat(metal): add inline byte state and HAL encoding for raw MSL`
  8. `feat(metal): expose ComputePassEncoder.SetBytes with pipeline-switch reconciliation`
- `manifest.txt`: exact base commit, expected `#541` and final tree hashes, and
  `sha256` checksums for every patch.

## Applying to a Clean `gogpu/wgpu` Checkout

```sh
git clone https://github.com/gogpu/wgpu.git
cd wgpu
git checkout --detach f716addf01b064ee8fe0b04ce80ecf38ed691f70
git am /path/to/patches/wgpu/upstream/0001-*.patch
git am /path/to/patches/wgpu/series/000*.patch
go build ./...
```
