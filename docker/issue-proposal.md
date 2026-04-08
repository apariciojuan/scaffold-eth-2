# Add Docker support for local development

## Summary

Add a `docker/` folder with `Dockerfile`, `compose.yaml`, and supporting files to enable one-command local development setup using Docker Compose.

## Motivation

Currently, setting up Scaffold-ETH 2 for local development requires:
1. Installing Node.js (>=20.18.3) with the correct version
2. Enabling Corepack for Yarn 3
3. Running `yarn install`
4. Opening 3 separate terminals for `yarn chain`, `yarn deploy`, and `yarn start`

With Docker, the entire setup becomes:
```bash
cd docker && docker compose up
```

This benefits:
- **New contributors**: No need to install Node.js, Yarn, or manage versions. Just Docker.
- **Workshops & hackathons**: Instructors can guarantee a consistent environment for all participants.
- **CI/CD pipelines**: A containerized setup is easier to integrate into automated testing workflows.
- **Reproducibility**: "Works on my machine" is eliminated.

## Proposed Changes

Everything lives inside a single `docker/` folder to keep the project root clean. Only `.dockerignore` and `.gitignore` are touched at root level:

```
docker/
├── Dockerfile        # Multi-stage build (chain, deployer, frontend)
├── compose.yaml      # Service orchestration with healthchecks
├── .env.example      # Template for environment variables
└── data/             # Persistent volumes (gitignored, auto-created)
    ├── hardhat/      # artifacts, cache, deployments, typechain-types
    └── nextjs/       # deployedContracts.ts

.dockerignore         # Build context optimization (root level, required by Docker)
```

### Architecture

```
cd docker && docker compose up
  │
  ├─ chain      → yarn chain     (hardhat node on port 8545)
  │                   ↓ healthcheck passes
  ├─ deployer   → yarn deploy    (compiles & deploys contracts, then exits)
  │                   ↓ exits successfully
  └─ frontend   → yarn start     (Next.js on port 3000)
```

- **deployer** uses `network_mode: "service:chain"` so `localhost:8545` resolves to the hardhat node without modifying any existing config.
- Bind-mount volumes (`docker/data/`) persist compiled artifacts and deployment data between restarts.
- All environment variables from existing `.env.example` files are supported.

### Usage

```bash
cd docker

# Start everything
docker compose up -d

# View logs
docker compose logs -f

# Stop
docker compose down

# Clean persistent data (fresh start)
rm -rf data/
```

## Considerations

- **Zero changes to existing workflow**: No existing files are modified (except adding entries to `.gitignore` and adding `.dockerignore`).
- **Minimal footprint on root**: Only `.dockerignore` at root (required by Docker). Everything else is inside `docker/`.
- Follows the `compose.yaml` naming convention (Docker Compose V2 standard).
- `docker/data/` is gitignored and auto-created by Docker on first run.
- Hardhat blockchain state is in-memory (same behavior as local), so it resets on restart. Compiled artifacts and deployments persist via volumes.
- Tested with Docker Engine 24+ and Docker Compose V2.

## Alternatives Considered

- **Files at root level**: More visible but clutters the project root, which conflicts with the "simple and minimal" vision.
- **Dev Containers**: More IDE-specific (VS Code). Docker Compose is more universal.
- **Single container**: Simpler but less flexible — can't restart services independently.
