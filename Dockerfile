# Escolhe a imagem base com PHP 8.2-FPM
ARG PHP_VERSION=8.2-fpm
FROM php:${PHP_VERSION}

# Diretório da aplicação
ARG APP_DIR=/var/www/html
ARG REDIS_LIB_VERSION=5.3.7

# Atualiza pacotes e instala dependências do sistema e PHP
RUN apt-get update && apt-get install -y --no-install-recommends \
    apt-utils \
    supervisor \
    nginx \
    unzip \
    zlib1g-dev \
    libzip-dev \
    libpng-dev \
    libpq-dev \
    libxml2-dev \
    libicu-dev \
    libssl-dev \
    libjpeg-dev \
    cron \
    npm \
    curl \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Instala extensões PHP nativas
RUN docker-php-ext-install -j$(nproc) \
    bcmath \
    fileinfo \
    gd \
    iconv \
    intl \
    mysqli \
    opcache \
    pdo \
    pdo_mysql \
    pdo_pgsql \
    pgsql \
    pcntl \
    session \
    simplexml \
    xml \
    zip

# Instala e habilita Redis e MongoDB via PECL
RUN pecl install redis-${REDIS_LIB_VERSION} \
    && docker-php-ext-enable redis

RUN pecl install mongodb \
    && docker-php-ext-enable mongodb

# Instala Composer
RUN curl -sS https://getcomposer.org/installer \
    | php -- --install-dir=/usr/local/bin --filename=composer

# Define diretório de trabalho
WORKDIR ${APP_DIR}

# Copia configuração do NGINX e Supervisor
COPY ./docker/nginx/nginx.conf /etc/nginx/nginx.conf
COPY ./docker/supervisord/supervisord.conf /etc/supervisor/
COPY ./docker/supervisord/conf/ /etc/supervisord.d/

# Define configurações do PHP
RUN cp /usr/local/etc/php/php.ini-production /usr/local/etc/php/php.ini

# Permissões da aplicação
RUN chmod -R 755 ${APP_DIR} \
    && chown -R www-data:www-data ${APP_DIR}

# Comando padrão: inicia Supervisor
CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/supervisord.conf"]

