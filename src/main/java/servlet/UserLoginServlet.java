package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import util.DBConnection;

@WebServlet("/UserLoginServlet")
public class UserLoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        if(email == null || password == null || email.isEmpty() || password.isEmpty()) {
            response.sendRedirect("userLogin.jsp?msg=Please+fill+all+fields");
            return;
        }

        try(Connection conn = DBConnection.getConnection()){
            String sql = "SELECT id, name FROM users WHERE email=? AND password=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, email);
            ps.setString(2, password); // Ideally, hash passwords in production
            ResultSet rs = ps.executeQuery();

            if(rs.next()) {
                // Login successful
                HttpSession session = request.getSession();
                session.setAttribute("userId", rs.getInt("id"));
                session.setAttribute("userName", rs.getString("name"));
                response.sendRedirect("userDashboard.jsp"); // Redirect to User Dashboard
            } else {
                // Invalid credentials
                response.sendRedirect("userLogin.jsp?msg=Invalid+email+or+password");
            }

            rs.close();
            ps.close();

        } catch(Exception e) {
            e.printStackTrace();
            response.sendRedirect("userLogin.jsp?msg=Error+occurred");
        }
    }
}
