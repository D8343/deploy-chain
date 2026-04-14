# -------------------------
# Composer dependencies build stage
# -------------------------
FROM composer:2 AS builder

WORKDIR /app

# Copy only composer files first (better cache usage)
COPY composer.json composer.lock ./

# Install production dependencies only
RUN composer install \
  --no-dev \
  --prefer-dist \
  --optimize-autoloader \
  --no-interaction \
  --no-progress

# Copy application source
COPY . .

# -------------------------
# Base runtime image (PHP-FPM)
# -------------------------
FROM php:8.4-fpm AS base

# Install system dependencies + PHP extensions required by Symfony + MySQL
RUN apt-get update && apt-get install -y \
  unzip \
  libzip-dev \
  libicu-dev \
  git \
  && docker-php-ext-install \
  zip \
  intl \
  pdo \
  pdo_mysql

WORKDIR /app

# Copy application from builder stage
COPY --from=builder /app /app

# Symfony required directories + permissions
RUN mkdir -p var/cache var/log && \
  chown -R www-data:www-data /app && \
  chmod -R 775 var

# -------------------------
# Test stage (PHPUnit)
# -------------------------
FROM base AS test

CMD ["vendor/bin/phpunit"]

# -------------------------
# Static analysis stages
# -------------------------
FROM base AS phpstan
CMD ["vendor/bin/phpstan", "analyse"]

FROM base AS psalm
CMD ["vendor/bin/psalm"]

FROM base AS cs
ENTRYPOINT ["vendor/bin/php-cs-fixer"]
CMD ["fix", "--dry-run", "--diff"]

# -------------------------
# Production runtime
# -------------------------
FROM base AS runtime

# Default command (PHP-FPM)
CMD ["php-fpm"]