# Symfony CI/CD Pipeline (Docker Multi-Stage)

## Overview

This project is a Symfony application featuring a fully automated CI/CD pipeline based on **Docker multi-stage builds**. It ensures high code quality and reliable deployments through rigorous automation.

**Key Features:**
- **Unit Testing:** PHPUnit integration
- **Static Analysis:** PHPStan & Psalm
- **Code Style:** PHP-CS-Fixer enforcement
- **Deployment:** Automated Staging & Manual Production workflows

---

## Architecture

### Docker Strategy

Each build produces an **immutable Docker image** tagged with the Git SHA: `symfonycicd:<git-sha>`.  
The `latest` tag is intentionally avoided to ensure traceability.

| Environment | Type | Description |
| :--- | :--- | :--- |
| **Development** | `dev` | Local development environment |
| **Staging** | `auto` | Auto-deployed on push to `staging` branch |
| **Production** | `manual` | Deployed manually via GitHub Actions |

---

## CI/CD Pipeline

### 1. Staging Pipeline (Automatic)

*Triggered on push to the `staging` branch.*

1. **Test:** Run unit tests (PHPUnit)
2. **Static Analysis:** Run PHPStan, Psalm
3. **Code Style:** Run PHP-CS-Fixer
4. **Build:** Create Docker image
5. **Publish:** Push image to Docker Hub
6. **Deploy:** Automatic deployment to Staging EC2

---

### 2. Production Pipeline (Manual)

*Triggered manually via GitHub Actions.*

1. **Select:** Choose an existing Docker image (Git SHA tag)
2. **Pull:** Fetch the verified image from Docker Hub
3. **Deploy:** Deploy to Production EC2
4. **Migrate:** Run database migrations
5. **Reload:** Recreate application container (rolling replacement)

---

## Quality Control & Build Stages

### Testing & Analysis

Tests are executed within dedicated Docker stages to guarantee environment consistency:

```bash
# Run Unit Tests
docker build --target test -t app:test .
docker run --rm app:test

# Run Static Analysis (PHPStan)
docker build --target phpstan -t app:phpstan .
docker run --rm app:phpstan

# Run Code Style (PHP-CS-Fixer)
docker build --target cs -t app:cs .
docker run --rm app:cs
```

## Dockerfile Multi-Stage Structure

The build process is divided into specialized stages to ensure a lean and secure final image:

* **test**: PHPUnit environment containing all development dependencies.
* **phpstan**: Static analysis dedicated to PHPStan checks.
* **psalm**: Static analysis dedicated to Psalm checks.
* **cs**: Code style validation using PHP-CS-Fixer.
* **runtime**: Optimized, production-ready image stripped of dev tools.

---

## Deployment Configuration

### Required GitHub Secrets

| Category | Secret Names |
| :--- | :--- |
| **Docker Hub** | `DOCKERHUB_USERNAME`, `DOCKERHUB_TOKEN` |
| **Staging (EC2)** | `EC2_STAGING_HOST`, `EC2_STAGING_USER`, `EC2_STAGING_SSH_KEY`, `STAGING_DATABASE_URL` |
| **Production (EC2)** | `EC2_PROD_HOST`, `EC2_PROD_USER`, `EC2_PROD_SSH_KEY`, `PROD_DATABASE_URL` |

---

## Tech Stack & Principles

### Stack
* **Core:** Symfony 8 / PHP 8+
* **Orchestration:** GitHub Actions
* **Containerization:** Docker multi-stage builds
* **Quality Assurance:** PHPUnit, PHPStan, Psalm, PHP-CS-Fixer
* **Infrastructure:** AWS EC2
* **Registry:** Docker Hub

### Key Principles
* **Immutable Docker images:** Tagging is strictly Git SHA-based.
* **Safe Rollback:** Rapid recovery via previous image redeployment.

---

## Goal

This project implements a production-ready CI/CD pipeline with:

* **Reproducible builds** for consistent environments.
* **Strict separation** between staging and production stages.
* **Artifact-based deployment** to ensure what is tested is what is deployed.
* **Controlled production promotion** workflow for maximum stability.