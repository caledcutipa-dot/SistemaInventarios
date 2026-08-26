package com.inventarios.dao;
import com.inventarios.conexion.Conexion; import com.inventarios.modelo.ItemOperacion; import java.sql.*; import java.util.*;
public class OperacionDAO {
 public int registrarCompra(int proveedor,int usuario,String comprobante,double impuesto,List<ItemOperacion> items)throws SQLException{
  return registrar("compra","detalle_compra",proveedor,usuario,comprobante,"FACTURA","",impuesto,items,true);
 }
 public int registrarVenta(int cliente,int usuario,String comprobante,String metodo,double impuesto,List<ItemOperacion> items)throws SQLException{
  return registrar("venta","detalle_venta",cliente,usuario,comprobante,"BOLETA",metodo,impuesto,items,false);
 }
 private int registrar(String cab,String det,int tercero,int usuario,String comprobante,String tipo,String metodo,double impuesto,List<ItemOperacion> items,boolean compra)throws SQLException{
  if(items.isEmpty())throw new SQLException("Debe agregar al menos un producto.");
  try(Connection c=Conexion.conectar()){
   c.setAutoCommit(false);
   try{
    double subtotal=0;for(ItemOperacion i:items)subtotal+=i.getSubtotal();double total=subtotal+impuesto;
    String insCab=compra?"INSERT INTO compra(id_proveedor,id_usuario,tipo_comprobante,numero_comprobante,subtotal,impuesto,total) VALUES(?,?,?,?,?,?,?)":"INSERT INTO venta(id_cliente,id_usuario,tipo_comprobante,numero_comprobante,metodo_pago,subtotal,impuesto,total) VALUES(?,?,?,?,?,?,?,?)";
    int id;
    try(PreparedStatement p=c.prepareStatement(insCab,Statement.RETURN_GENERATED_KEYS)){
     p.setInt(1,tercero);p.setInt(2,usuario);p.setString(3,tipo);p.setString(4,comprobante);
     if(compra){p.setDouble(5,subtotal);p.setDouble(6,impuesto);p.setDouble(7,total);}else{p.setString(5,metodo);p.setDouble(6,subtotal);p.setDouble(7,impuesto);p.setDouble(8,total);}p.executeUpdate();
     try(ResultSet r=p.getGeneratedKeys()){if(!r.next())throw new SQLException("No se pudo obtener el ID de la operación.");id=r.getInt(1);}
    }
    String insDet=compra?"INSERT INTO detalle_compra(id_compra,id_producto,cantidad,precio,subtotal) VALUES(?,?,?,?,?)":"INSERT INTO detalle_venta(id_venta,id_producto,cantidad,precio,subtotal) VALUES(?,?,?,?,?)";
    for(ItemOperacion i:items){
     int anterior;try(PreparedStatement q=c.prepareStatement("SELECT stock FROM producto WHERE id_producto=? FOR UPDATE")){q.setInt(1,i.getIdProducto());try(ResultSet r=q.executeQuery()){if(!r.next())throw new SQLException("Producto no encontrado: "+i.getNombre());anterior=r.getInt(1);}}
     int nuevo=compra?anterior+i.getCantidad():anterior-i.getCantidad(); if(!compra&&nuevo<0)throw new SQLException("Stock insuficiente para: "+i.getNombre()+". Disponible: "+anterior);
     try(PreparedStatement p=c.prepareStatement(insDet)){p.setInt(1,id);p.setInt(2,i.getIdProducto());p.setInt(3,i.getCantidad());p.setDouble(4,i.getPrecio());p.setDouble(5,i.getSubtotal());p.executeUpdate();}
     try(PreparedStatement p=c.prepareStatement("UPDATE producto SET stock=? WHERE id_producto=?")){p.setInt(1,nuevo);p.setInt(2,i.getIdProducto());p.executeUpdate();}
     try(PreparedStatement p=c.prepareStatement("INSERT INTO movimiento_inventario(id_producto,tipo,referencia,cantidad,stock_anterior,stock_nuevo,id_usuario,observacion) VALUES(?,?,?,?,?,?,?,?)")){
      p.setInt(1,i.getIdProducto());p.setString(2,compra?"ENTRADA":"SALIDA");p.setString(3,(compra?"COMPRA-":"VENTA-")+id);p.setInt(4,i.getCantidad());p.setInt(5,anterior);p.setInt(6,nuevo);p.setInt(7,usuario);p.setString(8,compra?"Ingreso por compra":"Salida por venta");p.executeUpdate();
     }
    }
    c.commit();return id;
   }catch(Exception e){c.rollback();if(e instanceof SQLException)throw (SQLException)e;throw new SQLException(e.getMessage(),e);}
   finally{c.setAutoCommit(true);}
  }
 }
}
