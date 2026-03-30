# Production Server Fix Instructions

## Issue: Missing vendor/autoload.php

### Quick Fix via cPanel Terminal:

1. **Navigate to project directory:**
   ```bash
   cd /home/urbannep/ghumtinepal.com/project_v10.2
   ```

2. **Install Composer dependencies:**
   ```bash
   composer install --no-dev --optimize-autoloader
   ```

3. **If composer not found, download it:**
   ```bash
   curl -sS https://getcomposer.org/installer | php
   php composer.phar install --no-dev --optimize-autoloader
   ```

4. **Set permissions:**
   ```bash
   chmod -R 755 storage bootstrap/cache
   chmod -R 777 storage/logs storage/framework
   ```

5. **Clear cache:**
   ```bash
   php artisan config:clear
   php artisan cache:clear
   ```

### Alternative: Upload vendor folder
If composer fails, copy the `vendor` folder from your local project to the server.

### File Manager Fix:
1. Go to cPanel File Manager
2. Navigate to `/home/urbannep/ghumtinepal.com/project_v10.2/`
3. Upload the `vendor` folder from your local project
4. Set folder permissions to 755