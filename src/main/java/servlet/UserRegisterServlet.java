package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Timestamp;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import util.DBConnection;

@WebServlet("/UserRegisterServlet")
public class UserRegisterServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String name = request.getParameter("name").trim();
        String email = request.getParameter("email").trim();
        String password = request.getParameter("password").trim();

        if(name.isEmpty() || email.isEmpty() || password.isEmpty()) {
            response.sendRedirect("userRegister.jsp?msg=Please fill all fields");
            return;
        }

        // Optional: hash password (not covered here, but recommended)
        // password = HashUtil.hash(password);

        try (Connection conn = DBConnection.getConnection()) {

            // Check if email already exists
            String checkSql = "SELECT id FROM users WHERE email=?";
            PreparedStatement checkStmt = conn.prepareStatement(checkSql);
            checkStmt.setString(1, email);
            ResultSet rs = checkStmt.executeQuery();
            if(rs.next()) {
                // Email already exists
                response.sendRedirect("userRegister.jsp?msg=Email already registered");
                rs.close();
                checkStmt.close();
                return;
            }
            rs.close();
            checkStmt.close();

            // Insert new user
            String insertSql = "INSERT INTO users(name, email, password, created_at) VALUES(?,?,?,?)";
            PreparedStatement ps = conn.prepareStatement(insertSql);
            ps.setString(1, name);
            ps.setString(2, email);
            ps.setString(3, password); // or hashed password
            ps.setTimestamp(4, new Timestamp(System.currentTimeMillis()));

            int i = ps.executeUpdate();
            ps.close();

            if(i > 0) {
                response.sendRedirect("userLogin.jsp?msg=Registration successful, please login");
            } else {
                response.sendRedirect("userRegister.jsp?msg=Registration failed, try again");
            }

        } catch(Exception e) {
            e.printStackTrace();
            response.sendRedirect("userRegister.jsp?msg=Error occurred: " + e.getMessage());
        }
    }
}
