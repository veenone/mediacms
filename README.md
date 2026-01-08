# MediaCMS with Keycloak OIDC Integration

A Docker Compose deployment of [MediaCMS](https://github.com/mediacms-io/mediacms) with OpenID Connect (OIDC) authentication via Keycloak.

## Features

- MediaCMS video/media platform
- OpenID Connect (OIDC) authentication with Keycloak
- Celery workers for async video processing
- PostgreSQL database
- Redis for caching and message broker

## Services

| Service | Description | Port |
|---------|-------------|------|
| mediacms | Main web application | 80, 443 |
| mediacms-worker | Celery worker for video transcoding | - |
| mediacms-beat | Celery beat scheduler | - |
| mediacms-db | PostgreSQL database | 5432 |
| redis | Redis cache/broker | 6379 |

## Quick Start

1. Copy the environment file and configure:
   ```bash
   cp .env.example .env
   ```

2. Edit `.env` with your Keycloak settings:
   ```
   KEYCLOAK_URL=https://your-keycloak-server.com
   KEYCLOAK_REALM=mediacms
   OIDC_CLIENT_ID=mediacms
   OIDC_CLIENT_SECRET=your-client-secret
   MEDIACMS_DB_PASSWORD=secure-password
   ```

3. Start the services:
   ```bash
   docker compose up -d
   ```

4. Access MediaCMS at http://localhost

## Keycloak Configuration

Create a client in Keycloak with:

- **Client ID**: `mediacms`
- **Client Protocol**: `openid-connect`
- **Access Type**: `confidential`
- **Valid Redirect URIs**: `http://your-mediacms-url/accounts/oidc/keycloak/login/callback/`
- **Web Origins**: `http://your-mediacms-url`

## Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `KEYCLOAK_URL` | Keycloak server URL | `http://localhost:8080` |
| `KEYCLOAK_REALM` | Keycloak realm name | `mediacms` |
| `OIDC_CLIENT_ID` | OIDC client ID | `mediacms` |
| `OIDC_CLIENT_SECRET` | OIDC client secret | - |
| `MEDIACMS_DB_PASSWORD` | PostgreSQL password | `mediacms_secret` |
| `PORTAL_NAME` | Site title | `MediaCMS` |
| `FRONTEND_HOST` | Public URL | `http://localhost` |

## Files

- `docker-compose.yml` - Service orchestration
- `entrypoint-wrapper.sh` - Custom entrypoint for OIDC configuration
- `local_settings.py` - Django settings (overwritten by entrypoint)
- `.env` - Environment configuration

## Commands

```bash
# Start services
docker compose up -d

# View logs
docker compose logs -f mediacms

# Restart after config changes
docker compose restart mediacms mediacms-worker mediacms-beat

# Stop services
docker compose down

# Access Django shell
docker compose exec mediacms python manage.py shell

# Create superuser
docker compose exec mediacms python manage.py createsuperuser
```

## Login

The login page at `/accounts/login/` includes a "Login with Keycloak" option that redirects to your Keycloak server for authentication.

## License

MediaCMS is licensed under AGPL-3.0. See the [MediaCMS repository](https://github.com/mediacms-io/mediacms) for details.
