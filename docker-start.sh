#!/usr/bin/env bash
set -e

# Render generates a raw base64 APP_KEY; Laravel expects the base64: prefix.
if [[ -n "${APP_KEY:-}" && "${APP_KEY}" != base64:* ]]; then
  export APP_KEY="base64:${APP_KEY}"
fi

cd /var/www/html

echo "Running migrations..."
php artisan migrate --force --no-interaction

echo "Seeding catalog..."
php artisan db:seed --class=CategoriaSeeder --force --no-interaction
php artisan db:seed --class=ProductoSeeder --force --no-interaction
php artisan db:seed --class=MenuCatalogoSeeder --force --no-interaction
php artisan db:seed --class=RenderDemoUserSeeder --force --no-interaction

echo "Caching Laravel configuration..."
php artisan config:cache
php artisan view:cache

echo "Starting Laravel server on port 80..."
exec php artisan serve --host=0.0.0.0 --port=80
