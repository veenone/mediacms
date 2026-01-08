# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a MediaCMS deployment configuration with Keycloak (OIDC) integration. MediaCMS is an open-source video and media CMS built with Django/React. This repository contains the docker-compose setup and local settings for running MediaCMS with Keycloak authentication.

## Tech Stack

- **Backend**: Python/Django, Django REST Framework, Celery (async tasks)
- **Frontend**: React, TypeScript, video.js
- **Database**: PostgreSQL 15
- **Cache/Message Broker**: Redis 7
- **Media Processing**: FFmpeg, Bento4
- **Authentication**: mozilla-django-oidc with Keycloak

## Common Commands

### Start Services
```bash
docker compose up -d
```

### View Logs
```bash
docker compose logs -f mediacms
docker compose logs -f mediacms-worker
```

### Access Django Shell
```bash
docker compose exec mediacms python manage.py shell
```

### Run Database Migrations
```bash
docker compose exec mediacms python manage.py migrate
```

### Create Superuser
```bash
docker compose exec mediacms python manage.py createsuperuser
```

### Restart After Config Changes
```bash
docker compose restart mediacms mediacms-worker mediacms-beat
```

## Development (Full MediaCMS Repo)

If working with the full MediaCMS source code:

```bash
# Start dev environment
docker compose -f docker-compose-dev.yaml up

# Run tests
docker compose exec --env TESTING=True -T web pytest

# Run single test file
docker compose exec --env TESTING=True -T web pytest tests/test_fixtures.py

# Run linting
pre-commit run --all

# Build frontend
docker compose -f docker-compose-dev.yaml exec frontend npm run dist
```

## Architecture

### Container Services
- `mediacms`: Main Django web application (ports 80, 443)
- `mediacms-worker`: Celery worker for async tasks (video transcoding, etc.)
- `mediacms-beat`: Celery beat scheduler for periodic tasks
- `mediacms-db`: PostgreSQL database for MediaCMS
- `redis`: Redis for caching and Celery message broker

### Key Paths (Inside Container)
- Application: `/home/mediacms.io/mediacms/`
- Media files: `/home/mediacms.io/mediacms/media_files/`
- Static files: `/home/mediacms.io/mediacms/static/`
- Logs: `/home/mediacms.io/mediacms/logs/`

### OIDC Integration
The `local_settings.py` configures mozilla-django-oidc for Keycloak. Authentication backends include both Django's ModelBackend (for local accounts) and OIDCAuthenticationBackend (for SSO). Keycloak runs on a separate server (configure endpoints via environment variables).

## Configuration

- `.env`: Environment variables (copy from `.env.example`)
- `local_settings.py`: Django settings override mounted into the container
- `docker-compose.yml`: Service orchestration

## Service URLs

- MediaCMS: http://localhost (or configured FRONTEND_HOST)
