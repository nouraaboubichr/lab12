package com.example.product;
import jakarta.validation.Valid;
import org.springframework.data.domain.Sort;
import org.springframework.http.*;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import java.util.List;
@RestController @RequestMapping("/api/products")
public class ProductController {
 private final ProductRepository repo;
 public ProductController(ProductRepository repo){this.repo=repo;}
 @GetMapping public List<Product> list(){return repo.findAll(Sort.by("id"));}
 @GetMapping("/{id}") public Product show(@PathVariable Integer id){return find(id);}
 @PostMapping public ResponseEntity<Product> create(@Valid @RequestBody ProductInput input){
  return ResponseEntity.status(HttpStatus.CREATED).body(repo.save(new Product(input.name(),input.price())));
 }
 @PutMapping("/{id}") public Product update(@PathVariable Integer id,@Valid @RequestBody ProductInput input){
  Product p=find(id);p.setName(input.name());p.setPrice(input.price());return repo.save(p);
 }
 @DeleteMapping("/{id}") public ResponseEntity<Void> delete(@PathVariable Integer id){
  repo.delete(find(id));return ResponseEntity.noContent().build();
 }
 private Product find(Integer id){return repo.findById(id).orElseThrow(()->new ResponseStatusException(HttpStatus.NOT_FOUND,"Product not found"));}
}
