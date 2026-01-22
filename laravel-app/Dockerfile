FROM wwongpai/composer:2 AS build
WORKDIR /app
RUN composer create-project --no-interaction --prefer-dist laravel/laravel:^11.0 /app
COPY routes/web.php /app/routes/web.php
RUN cp /app/.env.example /app/.env \
  && php /app/artisan key:generate --force

FROM wwongpai/php:8.4-apache
WORKDIR /var/www/html
COPY --from=build /app /var/www/html
RUN rm -f /var/www/html/bootstrap/cache/*.php \
  && chown -R www-data:www-data /var/www/html \
  && chmod -R 775 /var/www/html/storage /var/www/html/bootstrap/cache \
  && a2enmod rewrite
EXPOSE 80
ENV APACHE_DOCUMENT_ROOT=/var/www/html/public
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf \
  && sed -ri -e 's!/var/www/!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf
CMD ["apache2-foreground"]
