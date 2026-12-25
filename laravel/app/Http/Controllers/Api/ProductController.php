<?php
namespace App\Http\Controllers\Api;
use App\Http\Controllers\Controller;
use App\Models\Product;
use Illuminate\Http\Request;
class ProductController extends Controller
{
 private function validated(Request $request): array {
  $validator=\Illuminate\Support\Facades\Validator::make($request->all(),['name'=>'required|string|max:255','price'=>'required|numeric|min:0|max:99999999.99|decimal:0,2']);
  if($validator->fails()) {
   throw new \Illuminate\Http\Exceptions\HttpResponseException(response()->json(['message'=>'Invalid product','errors'=>$validator->errors()],400));
  }
  return $validator->validated();
 }
 public function index(){return response()->json(Product::orderBy('id')->get(['id','name','price']));}
 public function show(Product $product){return response()->json($product);}
 public function store(Request $request){return response()->json(Product::create($this->validated($request))->fresh(),201);}
 public function update(Request $request,Product $product){$product->update($this->validated($request));return response()->json($product->fresh());}
 public function destroy(Product $product){$product->delete();return response()->noContent();}
}
