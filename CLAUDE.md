# Loris

C++17 class library for analysis, manipulation and synthesis of sound using the
Reassigned Bandwidth-Enhanced Additive Sound Model, with a SWIG Python module
and command-line utilities. The maintainer, Kelly Fitz, is the library's
original author, so there is no need to explain the DSP or the sound model.

## Layout

- `src/`: the core library (`libloris`), including the fast block synthesizer
  in `src/fast-synth-src/`
- `scripting/`: SWIG Python module (`import loris`)
- `utils/`: the `loris-*` command-line tools
- `test/`: CTest suite (`test_*.cpp`), plus `clarinet.aiff` and `flute.aiff`
- `doc/`: Doxygen API docs and format notes
- `demo/`: Python morph demo

## Build and test

CMake is the only build system. The presets carry all environment setup,
including the project venv (`.venv/`) and the Homebrew path, so use them rather
than bare `cmake` invocations:

```bash
cmake --preset default && cmake --build --preset default && ctest --preset default
cmake --install build --prefix .venv      # refresh the Python module in the venv
```

Presets: `default`, `release`, `nofftw` for local work; `ci`, `ci-release`,
`ci-nofftw` are what GitHub Actions runs on Ubuntu and macOS. When you do run
cmake by hand, give explicit `-S`/`-B` paths.

The build is warning-free and should stay that way. Docs build with
`cmake --build build --target docs`.

## Settled decisions

These are the author's calls and are not open for re-proposal:

- **`PartialList` stays a `std::list`.** Iterator stability across
  insertion and erasure, and O(1) splice, are relied on throughout
  (Distiller, Collator, morphing). Do not suggest `std::vector`, even as a
  profiling-gated optimization.
- **FFTW stays optional.** The bundled `fftsg.c` FFT is a supported
  configuration (`-DLORIS_FFTW=OFF`, the `nofftw` presets).
- **Do not change the NoiseGenerator PRNG or the synthesis math.** Either
  changes rendered output bit for bit and silently invalidates reference
  comparisons.
- **Version has one source:** `project(Loris VERSION …)` in the top-level
  `CMakeLists.txt`, flowing to `loris.h` and `loris.version()`. The library
  SOVERSION in `src/CMakeLists.txt` is a separate ABI lineage.
- Python packaging, if it happens, uses scikit-build-core, not Poetry.

## Verifying changes

Beyond the test suite, a change that should not alter output is checked by
analyzing and resynthesizing `test/clarinet.aiff` and confirming the SDIF and
AIFF products are byte-identical to those from before the change. Say so in the
commit message when you have done this.

## Formatting

`.clang-format` defines the style, and the installed pre-commit hook
(`.pre-commit-config.yaml`) rejects commits that don't match it. A Claude Code
hook in `.claude/settings.json` runs `clang-format -i` after every edit to a
C/C++ source file, so edited files should already be conformant.

## Git and pull requests

- `master` is protected by a repository ruleset that binds the owner too:
  no direct pushes, no force pushes. Every change goes on a topic branch and
  through a pull request, gated on all six CI jobs.
- Open the PR, report the CI status, and stop. Kelly reviews and merges every
  PR personally: never run `gh pr merge` and never enable auto-merge.
- Tags are protected against moving and deletion. Creating a new release tag
  is allowed; `RELEASING.md` has the procedure.
- Commit messages: a short imperative subject, then prose paragraphs saying
  what was wrong, why the change is right, and how it was verified. Explain
  the reasoning rather than listing the diff.

## Local working documents

`PROJECT-STATUS.md` (live status and roadmap) and `PLAN-*.md` files are
gitignored and exist only in the main checkout. Read `PROJECT-STATUS.md` when
resuming work, and keep it consistent with `README.md`.
