# InfraPilot CLI

Public distribution for the InfraPilot command-line client (`infra`).

Source code remains in the private `infra-fleet` monorepo. This repository publishes:

- `install.sh` (Linux/macOS, checksum verified, no sudo)
- GitHub Release assets for Linux / macOS / Windows (amd64 + arm64)
- SHA-256 `checksums.txt` and Syft SBOMs

## Install (Linux / macOS)

```bash
curl -fsSL https://raw.githubusercontent.com/JuruSysadmin/infrapilot-cli/main/install.sh \
  | bash -s -- --version 0.4.0 --dir "$HOME/.local/bin"
```

Ensure `~/.local/bin` is on your `PATH`.

## Windows

Download the zip + `checksums.txt` from [Releases](https://github.com/JuruSysadmin/infrapilot-cli/releases), verify SHA-256, extract to a user-local directory, and add it to `PATH`. See [INSTALL.md](./INSTALL.md).

## First commands

```bash
infra version
infra login --endpoint https://api.infrapilot.lat --token-file ./token
infra whoami
```

Default API: `https://api.infrapilot.lat` (OpenAPI 0.2.30).  
Do not use bootstrap break-glass as the default login path.

## Releases

- Tag scheme: `cli/vX.Y.Z` (independent of Cloud/infrad trains)
- Latest: https://github.com/JuruSysadmin/infrapilot-cli/releases/tag/cli/v0.4.0

## Limitations

- macOS/Windows binaries are cross-built; native smoke is validated on Linux hosts for this release.
- Interactive `infra ssh` terminal UX is tracked separately (Agent 3).
- Cosign signatures are not published for `cli/v0.4.0` (keyless path reserved, not yet validated).
