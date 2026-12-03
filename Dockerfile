# --- Tahap 1: build asset (Vite + Tailwind) memakai Node ---
FROM node:24-bookworm-slim AS assets
WORKDIR /build
COPY package.json package-lock.json ./
RUN npm ci --ignore-scripts
COPY resources ./resources
COPY vite.config.js tailwind.config.js postcss.config.js ./
RUN npm run build

# --- Tahap 2: image akhir, PHP 8.4 + Apache ---
FROM php:8.4-apache-bookworm
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates unzip libpng-dev libjpeg62-turbo-dev libfreetype6-dev libwebp-dev libzip-dev libonig-dev libicu-dev \
    && docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp \
    && docker-php-ext-install -j$(nproc) gd mbstring pdo_mysql zip intl opcache \
    && a2enmod rewrite headers \
    && sed -i 's|/var/run/apache2|/tmp/apache2/run|g; s|/var/lock/apache2|/tmp/apache2/lock|g; s|/var/log/apache2|/tmp/apache2/log|g' /etc/apache2/envvars \
    && rm -rf /var/lib/apt/lists/*
COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer
WORKDIR /app
COPY . .
RUN composer install --no-dev --prefer-dist --no-interaction --optimize-autoloader
COPY --from=assets /build/public/build ./public/build
COPY deploy/apache.conf /etc/apache2/sites-available/000-default.conf
COPY deploy/php.ini /usr/local/etc/php/conf.d/evidence.ini
# Hapus karakter CRLF (Windows) agar skrip bisa jalan di Linux, lalu beri izin eksekusi
RUN sed -i 's/\r$//' deploy/start.sh && chmod +x deploy/start.sh
ENV APP_ENV=production APP_DEBUG=false LOG_CHANNEL=stderr \
    LARAVEL_STORAGE_PATH=/tmp/evidence-storage EVIDENCE_TEMP_PATH=/tmp/evidence-files \
    VIEW_COMPILED_PATH=/tmp/evidence-storage/framework/views
EXPOSE 80
CMD ["/app/deploy/start.sh"]