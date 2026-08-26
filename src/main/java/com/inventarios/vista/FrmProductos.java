package com.inventarios.vista;

import com.inventarios.dao.*;
import com.inventarios.modelo.*;
import javax.swing.*;
import javax.swing.table.DefaultTableModel;
import java.awt.*;

public class FrmProductos extends JFrame {
    private final ProductoDAO dao=new ProductoDAO();
    private final CategoriaDAO catDAO=new CategoriaDAO();
    private final ProveedorDAO provDAO=new ProveedorDAO();
    private JTextField codigo,nombre,descripcion,compra,venta,stock,minimo,maximo,buscar;
    private JComboBox<Categoria> categoria; private JComboBox<Proveedor> proveedor; private JComboBox<String> unidad;
    private JTable tabla; private DefaultTableModel modelo; private int id=0;

    public FrmProductos(){
        setTitle("Gestión de Inventario - Productos");setSize(1120,700);setLocationRelativeTo(null);setDefaultCloseOperation(DISPOSE_ON_CLOSE);
        construir();cargarCombos();cargarTabla("");
    }

    private void construir(){
        JPanel root=new JPanel(new BorderLayout(8,8));root.setBorder(BorderFactory.createEmptyBorder(12,12,12,12));
        JLabel t=new JLabel("GESTIÓN DE INVENTARIO - PRODUCTOS",SwingConstants.CENTER);t.setFont(new Font("SansSerif",Font.BOLD,22));root.add(t,BorderLayout.NORTH);

        JPanel f=new JPanel(new GridLayout(5,4,6,6));
        codigo=new JTextField();nombre=new JTextField();descripcion=new JTextField();unidad=new JComboBox<>(new String[]{"UNIDAD","CAJA","DOCENA","KG","LITRO","PAQUETE"});
        categoria=new JComboBox<>();proveedor=new JComboBox<>();compra=new JTextField();venta=new JTextField();stock=new JTextField("0");
        minimo=new JTextField("5");maximo=new JTextField("100");
        f.add(new JLabel("Código"));f.add(codigo);f.add(new JLabel("Nombre"));f.add(nombre);
        f.add(new JLabel("Descripción"));f.add(descripcion);f.add(new JLabel("Unidad"));f.add(unidad);
        f.add(new JLabel("Categoría"));f.add(categoria);f.add(new JLabel("Proveedor"));f.add(proveedor);
        f.add(new JLabel("Precio compra"));f.add(compra);f.add(new JLabel("Precio venta"));f.add(venta);
        f.add(new JLabel("Stock inicial"));f.add(stock);f.add(new JLabel("Stock mínimo"));f.add(minimo);
        JPanel top=new JPanel(new BorderLayout(5,5));top.add(f,BorderLayout.CENTER);
        JPanel botones=new JPanel(new FlowLayout(LEFT));
        JButton nuevo=new JButton("NUEVO"),guardar=new JButton("GUARDAR"),actualizar=new JButton("ACTUALIZAR"),eliminar=new JButton("ELIMINAR"),limpiar=new JButton("LIMPIAR");
        botones.add(nuevo);botones.add(guardar);botones.add(actualizar);botones.add(eliminar);botones.add(limpiar);top.add(botones,BorderLayout.SOUTH);

        buscar=new JTextField();JButton btnBuscar=new JButton("BUSCAR");JPanel bus=new JPanel(new BorderLayout(5,5));
        bus.add(new JLabel("Código / nombre:"),BorderLayout.WEST);bus.add(buscar);bus.add(btnBuscar,BorderLayout.EAST);

        modelo=new DefaultTableModel(new String[]{"ID","Código","Producto","Categoría","Proveedor","Compra","Venta","Stock","Mín.","Máx.","Estado"},0){
            public boolean isCellEditable(int r,int c){return false;}
        };
        tabla=new JTable(modelo);tabla.setSelectionMode(ListSelectionModel.SINGLE_SELECTION);
        tabla.getSelectionModel().addListSelectionListener(e->{if(!e.getValueIsAdjusting())seleccionar();});

        JPanel center=new JPanel(new BorderLayout(5,5));center.add(bus,BorderLayout.NORTH);center.add(new JScrollPane(tabla),BorderLayout.CENTER);
        root.add(top,BorderLayout.CENTER);root.add(center,BorderLayout.SOUTH);
        // Corregir distribución: formulario + tabla en el centro
        JPanel contenido=new JPanel(new BorderLayout(8,8));contenido.add(top,BorderLayout.NORTH);contenido.add(center,BorderLayout.CENTER);
        root.remove(top);root.remove(center);root.add(contenido,BorderLayout.CENTER);setContentPane(root);

        nuevo.addActionListener(e->limpiar());limpiar.addActionListener(e->limpiar());guardar.addActionListener(e->guardar());
        actualizar.addActionListener(e->actualizar());eliminar.addActionListener(e->eliminar());btnBuscar.addActionListener(e->cargarTabla(buscar.getText()));
        buscar.addActionListener(e->cargarTabla(buscar.getText()));
    }

    private void cargarCombos(){
        categoria.removeAllItems();for(Categoria c:catDAO.listar())categoria.addItem(c);
        proveedor.removeAllItems();for(Proveedor p:provDAO.listar())proveedor.addItem(p);
    }

    private void cargarTabla(String filtro){
        modelo.setRowCount(0);
        for(Producto p:dao.listar(filtro)){
            String estado=p.getStock()<=p.getStockMinimo()?"STOCK BAJO":p.getStock()>p.getStockMaximo()?"SOBRESTOCK":"NORMAL";
            modelo.addRow(new Object[]{p.getIdProducto(),p.getCodigo(),p.getNombre(),p.getNombreCategoria(),p.getNombreProveedor(),
                String.format("%.2f",p.getPrecioCompra()),String.format("%.2f",p.getPrecioVenta()),p.getStock(),p.getStockMinimo(),p.getStockMaximo(),estado});
        }
    }

    private Producto leer(){
        if(codigo.getText().isBlank()||nombre.getText().isBlank()||categoria.getSelectedItem()==null||proveedor.getSelectedItem()==null)
            throw new IllegalArgumentException("Complete código, nombre, categoría y proveedor.");
        double pc=Double.parseDouble(compra.getText()),pv=Double.parseDouble(venta.getText());
        int st=Integer.parseInt(stock.getText()),mi=Integer.parseInt(minimo.getText()),ma=Integer.parseInt(maximo.getText());
        if(pc<0||pv<0||st<0||mi<0||ma<mi)throw new IllegalArgumentException("Revise precios y límites de stock.");
        Categoria c=(Categoria)categoria.getSelectedItem();Proveedor p=(Proveedor)proveedor.getSelectedItem();
        Producto x=new Producto();x.setIdProducto(id);x.setCodigo(codigo.getText().trim());x.setNombre(nombre.getText().trim());x.setDescripcion(descripcion.getText().trim());
        x.setIdCategoria(c.getIdCategoria());x.setIdProveedor(p.getIdProveedor());x.setUnidadMedida((String)unidad.getSelectedItem());
        x.setPrecioCompra(pc);x.setPrecioVenta(pv);x.setStock(st);x.setStockMinimo(mi);x.setStockMaximo(ma);return x;
    }

    private void guardar(){try{if(dao.insertar(leer())){ok("Producto registrado.");limpiar();cargarTabla(buscar.getText());}else error("No se pudo registrar. ¿El código ya existe?");}catch(Exception e){error(e.getMessage());}}
    private void actualizar(){if(id==0){error("Seleccione un producto.");return;}try{if(dao.actualizar(leer())){ok("Producto actualizado.");limpiar();cargarTabla(buscar.getText());}else error("No se pudo actualizar.");}catch(Exception e){error(e.getMessage());}}
    private void eliminar(){if(id==0){error("Seleccione un producto.");return;}if(JOptionPane.showConfirmDialog(this,"¿Desactivar producto?","Confirmar",JOptionPane.YES_NO_OPTION)==JOptionPane.YES_OPTION){if(dao.eliminar(id)){ok("Producto desactivado.");limpiar();cargarTabla(buscar.getText());}}}

    private void seleccionar(){
        int r=tabla.getSelectedRow();if(r<0)return;id=(int)modelo.getValueAt(r,0);codigo.setText(""+modelo.getValueAt(r,1));nombre.setText(""+modelo.getValueAt(r,2));
        compra.setText(""+modelo.getValueAt(r,5));venta.setText(""+modelo.getValueAt(r,6));stock.setText(""+modelo.getValueAt(r,7));minimo.setText(""+modelo.getValueAt(r,8));maximo.setText(""+modelo.getValueAt(r,9));
        String cn=""+modelo.getValueAt(r,3),pn=""+modelo.getValueAt(r,4);
        for(int i=0;i<categoria.getItemCount();i++)if(categoria.getItemAt(i).getNombre().equals(cn))categoria.setSelectedIndex(i);
        for(int i=0;i<proveedor.getItemCount();i++)if(proveedor.getItemAt(i).getRazonSocial().equals(pn))proveedor.setSelectedIndex(i);
    }

    private void limpiar(){id=0;codigo.setText("");nombre.setText("");descripcion.setText("");compra.setText("");venta.setText("");stock.setText("0");minimo.setText("5");maximo.setText("100");tabla.clearSelection();codigo.requestFocus();}
    private void ok(String m){JOptionPane.showMessageDialog(this,m,"Sistema",JOptionPane.INFORMATION_MESSAGE);}
    private void error(String m){JOptionPane.showMessageDialog(this,m,"Validación",JOptionPane.WARNING_MESSAGE);}
    public static void main(String[] a){SwingUtilities.invokeLater(()->new FrmProductos().setVisible(true));}
}
