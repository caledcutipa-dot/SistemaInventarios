package com.inventarios.dao;

import com.inventarios.conexion.Conexion;
import com.inventarios.modelo.Usuario;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class UsuarioDAO {

    public Usuario validarLogin(String usuario, String password) {

        String sql = """
            SELECT u.id_usuario,
                   u.usuario,
                   u.password,
                   u.nombre_completo,
                   u.correo,
                   u.id_rol,
                   r.nombre AS nombre_rol,
                   u.estado
            FROM usuario u
            INNER JOIN rol r ON u.id_rol = r.id_rol
            WHERE u.usuario = ?
              AND u.password = ?
              AND u.estado = 1
            LIMIT 1
            """;

        try (Connection cn = Conexion.conectar();
             PreparedStatement ps = cn.prepareStatement(sql)) {

            ps.setString(1, usuario);
            ps.setString(2, password);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    Usuario u = new Usuario();

                    u.setIdUsuario(rs.getInt("id_usuario"));
                    u.setUsuario(rs.getString("usuario"));
                    u.setPassword(rs.getString("password"));
                    u.setNombreCompleto(rs.getString("nombre_completo"));
                    u.setCorreo(rs.getString("correo"));
                    u.setIdRol(rs.getInt("id_rol"));
                    u.setNombreRol(rs.getString("nombre_rol"));
                    u.setEstado(rs.getBoolean("estado"));

                    return u;
                }
            }

        } catch (SQLException e) {
            System.err.println("Error al validar usuario: " + e.getMessage());
        }

        return null;
    }
}
