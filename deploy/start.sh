#!/bin/sh
set -eu
umask 077
: "${APP_KEY:?APP_KEY must be configured}"
: "${DB_HOST:?DB_HOST must be configured}"
: "${DB_DATABASE:?DB_DATABASE must be configured}"
: "${DB_USERNAME:?DB_USERNAME must be configured}"
mkdir -p /tmp/evidence-bootstrap/cache /tmp/evidence-files \
    /tmp/apache2/run /tmp/apache2/lock /tmp/apache2/log \
    /tmp/evidence-storage/framework/cache/data /tmp/evidence-storage/framework/views \
    /tmp/evidence-storage/framework/sessions /tmp/evidence-storage/logs
cp /app/bootstrap/cache/*.php /tmp/evidence-bootstrap/cache/ 2>/dev/null || true
export APP_SERVICES_CACHE=/tmp/evidence-bootstrap/cache/services.php
export APP_PACKAGES_CACHE=/tmp/evidence-bootstrap/cache/packages.php
export APP_CONFIG_CACHE=/tmp/evidence-bootstrap/cache/config.php
export APP_ROUTES_CACHE=/tmp/evidence-bootstrap/cache/routes.php
export APP_EVENTS_CACHE=/tmp/evidence-bootstrap/cache/events.php
cd /app
php artisan config:cache --no-ansi
chown -R www-data:www-data /tmp/evidence-bootstrap /tmp/evidence-files /tmp/evidence-storage
exec apache2-foreground