<?php

use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    \Log::info('Laravel root endpoint called');
    return 'laravel-ssi-demo ok';
});

Route::get('/work', function () {
    \Log::info('Laravel work endpoint called');
    usleep(100000);
    return 'laravel-ssi-demo work done';
});
