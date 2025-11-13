# Usa uma imagem base oficial do PHP FPM (FastCGI Process Manager) com Alpine (mais leve e estável)
FROM php:8.2-fpm-alpine

# Instala as dependências necessárias para o Laravel e extensões PHP usando o 'apk'
RUN apk update && apk add --no-cache \
    # CORREÇÃO: Usando 'oniguruma-dev' (o nome de compilação da biblioteca)
    oniguruma-dev \
    libzip-dev \
    unzip \
    git \
    # Dependências de Imagem (para a extensão gd)
    libjpeg-turbo-dev \
    libpng-dev \
    # Cliente MySQL (para permitir a comunicação com o container 'db')
    mysql-client \
    # Limpa o cache do apk para manter a imagem pequena
    && rm -rf /var/cache/apk/*

# Instala as extensões PHP, compilando-as com as dependências instaladas acima
RUN docker-php-ext-install pdo_mysql exif pcntl bcmath gd zip opcache

# Copia o binário do Composer para uso global dentro do container
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Define o diretório de trabalho padrão
WORKDIR /var/www/html

# Copia todo o código da sua aplicação para o container
COPY . .

# Configura as permissões de escrita (crucial para o storage e cache do Laravel)
# O usuário 'www-data' é o padrão para FPM/servidores web