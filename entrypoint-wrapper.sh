#!/bin/bash
set -e

# Run the original entrypoint first (this copies the default local_settings.py)
/home/mediacms.io/mediacms/deploy/docker/entrypoint.sh true

# Add OpenID Connect provider to INSTALLED_APPS in settings.py
# We insert it after the SAML provider line
if ! grep -q "allauth.socialaccount.providers.openid_connect" /home/mediacms.io/mediacms/cms/settings.py; then
    sed -i 's/"allauth.socialaccount.providers.saml",/"allauth.socialaccount.providers.saml",\n    "allauth.socialaccount.providers.openid_connect",/' /home/mediacms.io/mediacms/cms/settings.py
fi

# Append our custom OIDC configuration to local_settings.py
cat >> /home/mediacms.io/mediacms/cms/local_settings.py << 'OIDC_CONFIG'

# =============================================================================
# Identity Providers Configuration
# =============================================================================
import os
USE_IDENTITY_PROVIDERS = True

# =============================================================================
# OpenID Connect (Keycloak) Configuration
# =============================================================================
KEYCLOAK_URL = os.getenv('KEYCLOAK_URL', 'http://localhost:8080')
KEYCLOAK_REALM = os.getenv('KEYCLOAK_REALM', 'mediacms')
OIDC_CLIENT_ID = os.getenv('OIDC_CLIENT_ID', 'mediacms')
OIDC_CLIENT_SECRET = os.getenv('OIDC_CLIENT_SECRET', '')

# Add OpenID Connect provider to allauth
SOCIALACCOUNT_PROVIDERS = {
    "openid_connect": {
        "APPS": [
            {
                "provider_id": "keycloak",
                "name": "Keycloak",
                "client_id": OIDC_CLIENT_ID,
                "secret": OIDC_CLIENT_SECRET,
                "settings": {
                    "server_url": f"{KEYCLOAK_URL}/realms/{KEYCLOAK_REALM}/.well-known/openid-configuration",
                },
            }
        ]
    }
}
OIDC_CONFIG

# Execute the original command
exec "$@"
