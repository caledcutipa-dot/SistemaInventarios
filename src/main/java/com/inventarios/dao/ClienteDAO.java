package com.inventarios.dao;
import com.inventarios.conexion.Conexion;
import com.inventarios.modelo.Cliente;
import java.sql.*; import java.util.*;
public class ClienteDAO {
 public List<Cliente> listar(){List<Cliente> l=new ArrayList<>(); String s="SELECT * FROM cliente WHERE estado=1 ORDER BY nombre";
  try(Connection c=Conexion.conectar();PreparedStatement p=c.prepareStatement(s);ResultSet r=p.executeQuery()){while(r.next()){Cliente x=new Cliente();x.setIdCliente(r.getInt("id_cliente"));x.setDocumento(r.getString("documento"));x.setNombre(r.getString("nombre"));x.setTelefono(r.getString("telefono"));x.setCorreo(r.getString("correo"));x.setDireccion(r.getString("direccion"));l.add(x);}}catch(SQLException e){System.err.println(e.getMessage());} return l;}
}
