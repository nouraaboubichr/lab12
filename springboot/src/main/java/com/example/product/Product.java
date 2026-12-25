package com.example.product;
import jakarta.persistence.*;
import java.math.BigDecimal;
@Entity @Table(name="products")
public class Product {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Integer id;
 @Column(nullable=false,length=255) private String name;
 @Column(nullable=false,precision=10,scale=2) private BigDecimal price;
 protected Product() {}
 public Product(String name,BigDecimal price){this.name=name;this.price=price;}
 public Integer getId(){return id;}
 public String getName(){return name;}
 public BigDecimal getPrice(){return price;}
 public void setName(String name){this.name=name;}
 public void setPrice(BigDecimal price){this.price=price;}
}
