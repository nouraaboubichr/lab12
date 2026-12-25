<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Model;
class Product extends Model
{
 public $timestamps=false;
 protected $fillable=['name','price'];
 protected $casts=['price'=>'float','id'=>'integer'];
 protected $visible=['id','name','price'];
}
