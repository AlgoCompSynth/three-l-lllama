# three-l-lllama

A pet container ("three-l lllama": Lua, LLVM, and LLMs) for developers exploring
local LLMs and the LLVM compiler infrastructure. Built with **Podman** from a
Debian trixie-backports base; developed on Bluefin Linux.

## What the image contains

- **llmman** plus CLI coding agents: Goose (`block-goose-cli`), Claude Code,
  Codex, OpenCode, Pi (installed via Homebrew)
- **LLVM 22** from <https://apt.llvm.org/>
- **Terra 1.2.2** (compiled from source), Lua 5.5, LuaJIT, Fennel, LuaRocks,
  pd-lua, faust, LÖVE
- **CUDA 13.3** (NVIDIA GPUs only; requires NVIDIA Container Toolkit on host)
- Homebrew, Starship prompt, Neovim, nerd fonts, tmux

## Repository layout

```
0-install-all.sh            Runs all installers on a host (PiOS-style; not the container path)
1-build-image.sh            podman image build (sources set-host-envars for args/flags)
2-run-container.sh          podman container run (auto CPU vs CUDA detection)
exec-container.sh           podman container exec into the running container as $USER
set-host-envars             Shared shell env: ARCH, COMPUTE_MODE, NVIDIA_FLAGS,
                            SECURITY_FLAGS, IMAGE_NAME, CONTAINER_NAME (sourced by scripts)
Containerfile               Image definition; runs installers/1-root-scripts.sh as root,
                            2-user-scripts.sh as the admin user; CMD /sbin/init
installers/                 Build-time scripts, copied into the image:
  set-installer-envars      Versions/paths: LLVM_VERSION=22, TERRA_VERSION, CUDA repo/package
  1-root-scripts.sh         Root phase: base-packages, trixie-cuda, llvm-apt, terralang
  2-user-scripts.sh         User phase: homebrew, command-line-base, ai-tools
  3-update-search-databases.sh  apt-file/mandb/updatedb
  *.sh                      Individual installer steps (apt packages, brew installs, etc.)
  nvim/, tmux.conf, starship.toml   Dotfiles/config deployed into the container
```

## Key conventions

- **Container lifecycle**: image `three-l-lllama-base:latest`; container name is
  `three-l-lllama-CUDA` or `three-l-lllama-CPU` depending on GPU detection in
  `set-host-envars` (x86_64 + `nvidia-ctk` + CDI GPU entries).
- **Installer pattern**: each installer script uses `set -eu`, sources
  `set-installer-envars`, logs to `$HOME/Logfiles/<name>.log`, and echoes
  progress (`....step` / `....Finished`). Follow this pattern when adding steps.
- **Root vs user split**: packages/system changes go in root scripts run during
  the Containerfile root phase; user-space tools (brew, agents) go in
  `2-user-scripts.sh` run as the admin user.
- Scripts are sourced or run from the repo root or `installers/` — paths matter
  (`pushd ./installers`, relative `source set-installer-envars`).
- Numbered script prefixes (`0-`, `1-`, `2-`) encode run order; keep names
  completion-friendly.
- Commit messages are short imperative summaries, often referencing issue
  numbers (e.g. `add pd-lua`, `only install cuda-nvcc #41`).
- Current branch: `release-candidate`.

## Working with this repo

- No compiled source lives here; changes are shell scripts, a Containerfile,
  and dotfiles. Validate shell changes with `bash -n <script>`.
- Full container builds are heavy (LLVM, CUDA, Terra compile); don't run
  `1-build-image.sh` unless explicitly asked.
- Don't commit secrets; `ADMIN_PASSWD` etc. come from the host environment via
  `set-host-envars`/build args.