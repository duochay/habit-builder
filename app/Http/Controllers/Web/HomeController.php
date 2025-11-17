<?php

namespace App\Http\Controllers\Web;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;

class HomeController extends Controller
{
    /**
     * Trang chủ mặc định
     */
    public function index()
    {
        // Trả về view welcome.blade.php (resources/views/welcome.blade.php)
        return view('welcome');
    }
}
