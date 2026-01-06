package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import util.DBConnection;

import java.io.File;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

@WebServlet("/DeleteNewsServlet")
public class DeleteNewsServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final String UPLOAD_DIR = "newsImages";

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if(session == null || session.getAttribute("adminUser") == null){
            response.sendRedirect("adminLogin.jsp");
            return;
        }

        String idStr = request.getParameter("id");
        if(idStr == null){
            response.sendRedirect("adminDashboard.jsp");
            return;
        }

        int id = Integer.parseInt(idStr);

        try(Connection conn = DBConnection.getConnection()){
            // First get the image name to delete the file
            String imageName = null;
            PreparedStatement ps1 = conn.prepareStatement("SELECT image FROM news WHERE id=?");
            ps1.setInt(1, id);
            ResultSet rs = ps1.executeQuery();
            if(rs.next()){
                imageName = rs.getString("image");
            }
            rs.close();
            ps1.close();

            // Delete news record from database
            PreparedStatement ps2 = conn.prepareStatement("DELETE FROM news WHERE id=?");
            ps2.setInt(1, id);
            int row = ps2.executeUpdate();
            ps2.close();

            // Delete the image file from server
            if(imageName != null && !imageName.isEmpty()){
                String uploadPath = getServletContext().getRealPath("") + File.separator + UPLOAD_DIR;
                File file = new File(uploadPath, imageName);
                if(file.exists()) file.delete();
            }

            response.sendRedirect("adminDashboard.jsp");

        } catch(Exception e){
            e.printStackTrace();
            response.getWriter().println("Error deleting news: " + e.getMessage());
        }
    }
}
