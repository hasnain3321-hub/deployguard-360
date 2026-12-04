# Automated Deployment and Rollback

DeployGuard 360 implements a controlled release experiment.

## Release lifecycle

- V1: Initial healthy release.
- V2: Updated healthy release.
- V3: Deliberately unhealthy release.
- Three consecutive HTTP 503 observations trigger rollback.
- The previous stable image is restored by immutable image ID.
- HTTP smoke tests and image identity verify recovery.
- Only one rollback attempt is performed.
- A JSON report records the recovery result and duration.

## Security

- Non-root containers.
- Read-only filesystem.
- Dropped Linux capabilities.
- CPU and memory limits.
- HIGH and CRITICAL vulnerability gate.
- GitHub Actions pinned to commit SHAs.

## Limitations

This is an isolated Docker release experiment.
The GitHub-hosted runner is temporary hosting.
The experiment is not a persistent production deployment.
Container replacement can cause brief downtime.
V2 and V3 inherit the scanned base image without adding packages.
The lab container is removed after testing.
