#!/bin/bash
# Production Deployment Fix Script

echo "Installing Composer dependencies..."

# Check if composer is available
if command -v composer &> /dev/null; then
    composer install --no-dev --optimize-autoloader
elif command -v php &> /dev/null; then
    # Download composer if not available
    curl -sS https://getcomposer.org/installer | php
    php composer.phar install --no-dev --optimize-autoloader
else
    echo "PHP not found. Please install PHP first."
    exit 1
fi

# Set proper permissions
chmod -R 755 storage bootstrap/cache
chmod -R 777 storage/logs storage/framework

# Clear cache
php artisan config:clear 2>/dev/null || true
php artisan cache:clear 2>/dev/null || true
php artisan view:clear 2>/dev/null || true

echo "Deployment completed!"