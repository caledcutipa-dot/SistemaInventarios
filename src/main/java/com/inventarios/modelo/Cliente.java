package com.inventarios.modelo;
public class Cliente {
    private int idCliente; private String documento,nombre,telefono,correo,direccion;
    public int getIdCliente(){return idCliente;} public void setIdCliente(int v){idCliente=v;}
    public String getDocumento(){return documento;} public void setDocumento(String v){documento=v;}
    public String getNombre(){return nombre;} public void setNombre(String v){nombre=v;}
    public String getTelefono(){return telefono;} public void setTelefono(String v){telefono=v;}
    public String getCorreo(){return correo;} public void setCorreo(String v){correo=v;}
    public String getDireccion(){return direccion;} public void setDireccion(String v){direccion=v;}
    @Override public String toString(){return documento+" - "+nombre;}
}
