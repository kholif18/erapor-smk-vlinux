FROM php:8.2-apache

# Install system dependencies
RUN apt-get update && apt-get install -y \
    libpq-dev \
    libpng-dev \
    libjpeg-dev \
    libfreetype6-dev \
    libzip-dev \
    libbz2-dev \
    libicu-dev \
    libonig-dev \
    libxml2-dev \
    libcurl4-openssl-dev \
    curl \
    unzip \
    && rm -rf /var/lib/apt/lists/*

# Configure and install PHP extensions
# (bz2, curl, fileinfo, gd, gettext, intl, mbstring, exif, openssl,
#  pdo_pgsql, pgsql, zip are enabled in the Windows installer's php.ini;
#  curl/fileinfo/mbstring/openssl/xml are already bundled in the image)
RUN docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install \
    pdo \
    pdo_pgsql \
    pgsql \
    gd \
    zip \
    bz2 \
    intl \
    mbstring \
    xml \
    bcmath \
    curl \
    exif \
    gettext

# PHP runtime settings (adapted from the Windows installer php.ini:
# upload 50G/post 4G/memory -1/time 0 there; sane container limits here.
# max_input_vars and default_socket_timeout keep the installer values.)
RUN { \
      echo 'upload_max_filesize = 512M'; \
      echo 'post_max_size = 512M'; \
      echo 'max_execution_time = 300'; \
      echo 'max_input_time = 300'; \
      echo 'max_input_vars = 50000'; \
      echo 'default_socket_timeout = 600'; \
      echo 'memory_limit = 1G'; \
      echo 'date.timezone = Asia/Jakarta'; \
      echo 'always_populate_raw_post_data = -1'; \
    } > /usr/local/etc/php/conf.d/99-erapor.ini

# Download and install ionCube Loader for Linux x86-64
# (Windows installer ships ioncube_loader_win_8.2.dll -> PHP 8.2)
RUN curl -o /tmp/ioncube.tar.gz https://downloads.ioncube.com/loader_downloads/ioncube_loaders_lin_x86-64.tar.gz \
    && tar -xzf /tmp/ioncube.tar.gz -C /tmp \
    && cp /tmp/ioncube/ioncube_loader_lin_8.2.so $(php -r "echo ini_get('extension_dir');")/ioncube_loader_lin_8.2.so \
    && echo "zend_extension=ioncube_loader_lin_8.2.so" > /usr/local/etc/php/conf.d/00-ioncube.ini \
    && rm -rf /tmp/ioncube*

# Configure Apache DocumentRoot to CodeIgniter's public directory
RUN sed -ri -e 's!/var/www/html!/var/www/html/public!g' /etc/apache2/sites-available/*.conf \
    && sed -ri -e 's!/var/www/!/var/www/html/public!g' /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf

# Configure Apache to listen on port 3154 inside the container
# (3154 = WebPort default of the SMK installer, see .encapp / configapp/config.php)
RUN sed -i 's/Listen 80/Listen 3154/g' /etc/apache2/ports.conf \
    && sed -i 's/<VirtualHost \*:80>/<VirtualHost \*:3154>/g' /etc/apache2/sites-available/*.conf

# Enable Apache mod_rewrite
RUN a2enmod rewrite

# Suppress AH00558 "could not reliably determine server's fully qualified domain name"
RUN echo 'ServerName localhost' >> /etc/apache2/apache2.conf

# Handle reverse proxy HTTPS termination
RUN echo 'SetEnvIf X-Forwarded-Proto "https" HTTPS=on' >> /etc/apache2/apache2.conf

# Set working directory
WORKDIR /var/www/html

# Expose the application port
EXPOSE 3154

# Start Apache in the foreground
CMD ["apache2-foreground"]
