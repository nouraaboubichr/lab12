const express = require('express');
const mysql = require('mysql2/promise');
const app = express();
app.use(express.json());
const db = mysql.createPool({
 host:process.env.DB_HOST || '127.0.0.1',user:process.env.DB_USER || 'lab',
 password:process.env.DB_PASSWORD || 'labpass',database:process.env.DB_NAME || 'products_db',
 connectionLimit:10,decimalNumbers:true,waitForConnections:true
});
const run = f => (req,res,next) => Promise.resolve(f(req,res)).catch(next);
function valid(b) {
 return b && typeof b.name==='string' && b.name.trim() && b.name.length<=255 &&
 typeof b.price==='number' && Number.isFinite(b.price) && b.price>=0 &&
 b.price<=99999999.99 && Math.abs(b.price*100-Math.round(b.price*100))<0.00001;
}
async function find(id){ const [rows]=await db.execute('SELECT id,name,price FROM products WHERE id=?',[id]);return rows[0]; }
app.get('/api/products',run(async(req,res)=>{const [rows]=await db.query('SELECT id,name,price FROM products ORDER BY id');res.json(rows);}));
app.get('/api/products/:id',run(async(req,res)=>{const p=await find(req.params.id);if(!p)return res.status(404).json({message:'Product not found'});res.json(p);}));
app.post('/api/products',run(async(req,res)=>{if(!valid(req.body))return res.status(400).json({message:'Invalid product'});const [result]=await db.execute('INSERT INTO products(name,price) VALUES (?,?)',[req.body.name,req.body.price]);res.status(201).json(await find(result.insertId));}));
app.put('/api/products/:id',run(async(req,res)=>{if(!valid(req.body))return res.status(400).json({message:'Invalid product'});const [result]=await db.execute('UPDATE products SET name=?,price=? WHERE id=?',[req.body.name,req.body.price,req.params.id]);if(!result.affectedRows)return res.status(404).json({message:'Product not found'});res.json(await find(req.params.id));}));
app.delete('/api/products/:id',run(async(req,res)=>{const [result]=await db.execute('DELETE FROM products WHERE id=?',[req.params.id]);if(!result.affectedRows)return res.status(404).json({message:'Product not found'});res.sendStatus(204);}));
app.use((err,req,res,next)=>{console.error(err.message);res.status(err.status===400?400:500).json({message:'Request failed'});});
app.listen(3000,'0.0.0.0',()=>console.log('Express API on port 3000'));
