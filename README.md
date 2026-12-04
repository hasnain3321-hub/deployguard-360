# DeployGuard 360

Automated CI/CD, Deployment Security and Safe Rollback.

## Technology Stack

- GitHub Actions
- Docker
- Python
- Bash
- HTML, CSS and JavaScript
- Trivy

## Architecture

```mermaid
flowchart TD
    A[GitHub Push] --> B[Unit Tests]
    B --> C[Docker Build]
    C --> D[Test Container]
    D --> E[Smoke Tests]
    E --> F[Security Checks]
    F --> G[Trivy Scan]
    G --> H[CI Report]
```

## Local Application

Dashboard: http://localhost:8099

Health endpoint: http://localhost:8099/health

## Verified Local Results

- Four unit tests passed
- Docker image built successfully
- Application version 1.0.0
- Healthy container
- Non-root user
- Read-only filesystem

## GitHub Actions

Automated testing, Docker build, smoke testing
and Trivy vulnerability scanning.

## Deployment Scope

GitHub-hosted runner deployments are temporary.

## Next Milestone

Automated deployment and safe rollback.

## Automated Release and Rollback Lab

DeployGuard 360 demonstrates automated release deployment,
failure detection and verified rollback to a stable Docker image.

See [Rollback Architecture](docs/rollback.md).

The GitHub Actions workflow runs the release experiment after
the vulnerability gate passes and uploads a JSON recovery report.
