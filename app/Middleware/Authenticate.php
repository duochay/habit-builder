<?php

namespace App\Http\Middleware;

use Illuminate\Auth\Middleware\Authenticate as Middleware;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class Authenticate extends Middleware
{
    /**
     * Xử lý khi chưa xác thực: trả JSON cho API, không redirect tới route('login').
     *
     * @param  \Illuminate\Http\Request  $request
     * @param  array  $guards
     * @return void
     */
    protected function unauthenticated($request, array $guards)
    {
        // Nếu request mong đợi JSON hoặc route bắt đầu bằng api/* -> trả JSON 401
        if ($request->expectsJson() || $request->is('api/*')) {
            abort(response()->json([
                'message' => 'Unauthenticated.'
            ], Response::HTTP_UNAUTHORIZED));
        }

        // Nếu là web request và bạn muốn redirect tới route login (nếu tồn tại), uncomment:
        // return redirect()->guest(route('login'));

        // Mặc định: trả 401 JSON để an toàn (tránh gọi route('login') khi không tồn tại)
        abort(response()->json([
            'message' => 'Unauthenticated.'
        ], Response::HTTP_UNAUTHORIZED));
    }

    /**
     * Ghi đè redirectTo để tránh fallback trả về route('login').
     */
    protected function redirectTo(Request $request): ?string
    {
        return null;
    }
}
