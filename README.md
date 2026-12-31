# Qualor scan action (Node TLS)

This action runs Qualor 0.20.1's Node-targeted CLI inside the official `qualor/scanner:0.20.1` image. It keeps Qualor's bundled analyzers and scanner entrypoint while using Node's TLS implementation for the server connection. Certificate and hostname verification remain enabled.

The CLI source is built from the pinned Qualor commit with its supported `build:node` target using Node.js 26.15.1. Pull requests and pushes to `main` are validated by `.gitea/workflows/ci.yml`. Run `.gitea/workflows/release.yml` manually to create a DateVer Gitea release and tag, then build and publish the tag. The release workflow checks out the DateVer tag and scans it with Qualor's `--tag` option, which records the release as a project version without applying a quality gate.

## Use

```yaml
- uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
  with:
    fetch-depth: 0
    persist-credentials: false
- uses: actions/qualor-scan-action@main
  with:
    server-url: ${{ vars.QUALOR_URL }}
    token: ${{ secrets.QUALOR_TOKEN }}
```

The token should be a project analysis token stored as a repository or organization secret. Pull requests from forks should be skipped because Gitea does not provide them with secrets.

## Inputs

| Input | Required | Description |
| --- | --- | --- |
| `server-url` | Yes | Qualor server URL. |
| `token` | Yes | Project analysis token, supplied from a secret. |
| `project-key` | No | Project key; defaults to `project.key` in `qualor.yml`, then the repository path. |
| `config` | No | Path to `qualor.yml` when it is not at the repository root. |
| `wait` | No | Wait for the gate and fail when it fails. Defaults to `true`. |
| `args` | No | Extra scan arguments separated by spaces. |

The `qualor/scanner` base image and CLI source are both pinned to 0.20.1 to match the server release. Update them together when Qualor is upgraded.

## Why the Node build

The failing CLI is compiled with Bun 1.3.13. Qualor 0.20.1 also ships a supported `build:node` CLI target. This action uses that target and runs it with the Node runtime in the scanner image, where the plain Node HTTPS probe succeeded. The action does not disable TLS verification or alter the proxy's TLS 1.3/PQC requirements.

The action wrapper is based on Qualor's MIT-licensed `qualor-dev/scan-action` v0.20.1. Qualor's CLI is MIT-licensed as well.
