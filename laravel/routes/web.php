<?php
use Illuminate\Support\Facades\Route;
Route::get('/', fn () => response()->json(['message' => 'LAB 8 API Laravel', 'products' => url('/api/products')]));
