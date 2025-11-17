<?php

use Laravel\Sanctum\Sanctum;

return [

    /*
    |--------------------------------------------------------------------------
    | Stateful Domains
    |--------------------------------------------------------------------------
    |
    | Với mobile app (Flutter, React Native...), không dùng cookie-based.
    | Vì vậy danh sách stateful domain có thể để rỗng hoặc localhost.
    |
    */
    'stateful' => explode(',', env(
        'SANCTUM_STATEFUL_DOMAINS',
        'localhost,127.0.0.1,127.0.0.1:8000'
    )),

    /*
    |--------------------------------------------------------------------------
    | Sanctum Guards
    |--------------------------------------------------------------------------
    |
    | Guard để Sanctum kiểm tra khi auth request.
    | Với API mobile → thường dùng "api".
    |
    */
    'guard' => ['web'],

    /*
    |--------------------------------------------------------------------------
    | Expiration Minutes
    |--------------------------------------------------------------------------
    |
    | Thời gian token hết hạn (phút).
    | null = token không hết hạn (chỉ hết khi revoke).
    |
    */
    'expiration' => null,

    /*
    |--------------------------------------------------------------------------
    | Token Prefix
    |--------------------------------------------------------------------------
    |
    | Tiện ích prefix token cho dễ quản lý / bảo mật.
    |
    */
    'token_prefix' => env('SANCTUM_TOKEN_PREFIX', ''),

    /*
    |--------------------------------------------------------------------------
    | Sanctum Middleware
    |--------------------------------------------------------------------------
    |
    | Với mobile app dùng Bearer token → không cần CSRF.
    | Giữ lại EncryptCookies để session web không bị lỗi.
    |
    */
    'middleware' => [
        'authenticate_session' => Laravel\Sanctum\Http\Middleware\AuthenticateSession::class,
        'encrypt_cookies'      => Illuminate\Cookie\Middleware\EncryptCookies::class,
        // ❌ Không cần validate_csrf_token cho mobile API
    ],

];
