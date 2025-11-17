<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;

class AchievementController extends Controller
{
    public function index()
    {
        $unlockedAchievements = auth()->user()->achievements;
        return response()->json($unlockedAchievements);
    }
}