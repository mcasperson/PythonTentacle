# Python Tentacle

Docker images running an Octopus Tentacle with Python, PowerShell, kubectl and Helm installed.
Pre-built images are published to GitHub Container Registry:

| Image | Purpose |
| --- | --- |
| `ghcr.io/mcasperson/pythonworker` | Registers the Tentacle as a worker |
| `ghcr.io/mcasperson/pythontarget` | Registers the Tentacle as a deployment target |

Tags: `latest` (main branch), `sha-<commit>`, and `<version>` for `v*` release tags.

# Run Worker

```
docker run -it -e OCTOPUS_API_KEY ghcr.io/mcasperson/pythonworker:latest
```

Optional environment variables:

| Variable | Default |
| --- | --- |
| `OCTOPUS_SERVER_URL` | `http://localhost` |
| `OCTOPUS_SPACE` | `Default` |
| `OCTOPUS_WORKER_POOL` | `Default` |
| `OCTOPUS_WORKER_NAME` | `TestWorker` |

# Run Target

The target registers with `https://mattc.octopus.app` in the `Scratchpad` space.

```
docker run -it -e OCTOPUS_API_KEY ghcr.io/mcasperson/pythontarget:latest
```

Optional environment variables:

| Variable | Default |
| --- | --- |
| `OCTOPUS_ENVIRONMENT` | `Development` |
| `OCTOPUS_ROLE` | `python` |
| `OCTOPUS_TARGET_NAME` | `TestTarget` |

# Build Locally

```
docker build . -t pythonworker
docker run -it -e OCTOPUS_API_KEY pythonworker

docker build -f Dockerfile-target . -t pythontarget
docker run -it -e OCTOPUS_API_KEY pythontarget
```
