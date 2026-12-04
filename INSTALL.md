# InfraPilot CLI — Installation

Official control-plane endpoint: **`https://api.infrapilot.lat`** (OpenAPI **0.2.30**).

CLI releases use independent tags: `cli/vX.Y.Z` (not Cloud/infrad trains).

**Public distribution:** [`JuruSysadmin/infrapilot-cli`](https://github.com/JuruSysadmin/infrapilot-cli)  
(The `infra-fleet` monorepo remains private.)

## Linux / macOS (recommended)

User-local install (**no sudo**):

```bash
curl -fsSL https://raw.githubusercontent.com/JuruSysadmin/infrapilot-cli/main/install.sh \
  | bash -s -- --version 0.4.0 --dir "$HOME/.local/bin"
```

Or latest `cli/v*` release:

```bash
curl -fsSL https://raw.githubusercontent.com/JuruSysadmin/infrapilot-cli/main/install.sh \
  | bash -s -- --dir "$HOME/.local/bin"
```

Ensure `~/.local/bin` is on `PATH`.

The installer:

1. Downloads the platform archive + `checksums.txt`
2. Verifies SHA-256
3. Installs `infra` into `--dir`

From a local GoReleaser `dist/` (RC / offline):

```bash
./apps/cli/scripts/install.sh \
  --version 0.4.0 \
  --base-url "file://$PWD/apps/cli/dist" \
  --dir "$HOME/.local/bin"
```

### Update

Re-run the installer with a newer `--version` into the same `--dir`.

### Uninstall

```bash
rm -f "$HOME/.local/bin/infra"
# optional: remove CLI config / keyring entry
infra logout   # if still on PATH
rm -f "${XDG_CONFIG_HOME:-$HOME/.config}/infrapilot/config.json"
```

Keyring secrets are stored via the OS secret service (`go-keyring`); remove the
`infrapilot` / context entry with your OS keyring UI if needed.

## Windows

1. Download the matching zip from the [public release](https://github.com/JuruSysadmin/infrapilot-cli/releases/tag/cli/v0.4.0), e.g.  
   `infra_0.4.0_Windows_x86_64.zip` or `infra_0.4.0_Windows_arm64.zip`
2. Download `checksums.txt` from the same release
3. Verify SHA-256 in PowerShell:

```powershell
Get-FileHash .\infra_0.4.0_Windows_x86_64.zip -Algorithm SHA256
# Compare to the line for that filename in checksums.txt
Expand-Archive .\infra_0.4.0_Windows_x86_64.zip -DestinationPath "$env:LOCALAPPDATA\InfraPilot\bin"
```

4. Add `%LOCALAPPDATA%\InfraPilot\bin` to your user `PATH`
5. Open a new terminal:

```powershell
infra version
infra login --endpoint https://api.infrapilot.lat --token-file .\token.txt
infra whoami
```

Uninstall: delete the folder and remove the PATH entry. Run `infra logout` first if available.

## First login

```bash
infra login --endpoint https://api.infrapilot.lat --token-file ./token
# --endpoint may be omitted; default is https://api.infrapilot.lat
infra whoami
```

- Use a normal Bearer API token (`infra_live_*` or equivalent).
- **Do not** use bootstrap break-glass as the default path.
- TLS verification is on by default (`--insecure` is opt-in only).
- Tokens go to the OS keyring by default (not `config.json`).
- Ephemeral override: `INFRAPILOT_API_TOKEN`.

## Platform validation notes

| Platform | Binary published | Native smoke in this release |
|----------|------------------|------------------------------|
| Linux amd64/arm64 | yes | Linux host smoke (install + version + whoami) |
| macOS amd64/arm64 | yes | Cross-built only — no native macOS runner here |
| Windows amd64/arm64 | yes | Cross-built only — no native Windows runner here |

Interactive `infra ssh` (WebSocket terminal) remains **Agent 3** scope and is not part of this distribution gate.

## Build from source

```bash
cd apps/cli
make build VERSION=0.4.0
./bin/infra version
```

See `docs/cli/DISTRIBUTION.md` for GoReleaser, SBOM, Cosign, and channel evaluation.
