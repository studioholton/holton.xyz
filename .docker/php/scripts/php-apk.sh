#update the apk repos
apk update

#grab the dependencies needed by php apps
apk add mysql-client \
        oniguruma-dev \
        openssh-client \
        unzip \
        zlib-dev \
        libzip-dev \
        icu-dev \
        openldap-dev \
        git \
        procps \
        libstdc++ \
        libgcc \
        libltdl \
        libtool \
        libpng-dev \
        libpq-dev \
        $PHPIZE_DEPS #comes from the php:7.x-fpm-alpine image
