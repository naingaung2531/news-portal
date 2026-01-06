package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import util.DBConnection;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.sql.Connection;
import java.sql.PreparedStatement;

@WebServlet("/EditNewsServlet")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024, // 1MB
        maxFileSize = 5 * 1024 * 1024,   // 5MB
        maxRequestSize = 10 * 1024 * 1024 // 10MB
)
public class EditNewsServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private static final String UPLOAD_DIR = "newsImages";

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if(session == null || session.getAttribute("adminUser") == null){
            response.sendRedirect("adminLogin.jsp");
            return;
        }

        request.setCharacterEncoding("UTF-8");

        String idStr = request.getParameter("id");
        String title = request.getParameter("title");
        String content = request.getParameter("content");
        String categoryIdStr = request.getParameter("category_id");
        int id = Integer.parseInt(idStr);
        int categoryId = (categoryIdStr != null && !categoryIdStr.isEmpty()) ? Integer.parseInt(categoryIdStr) : 0;

        Part filePart = request.getPart("newsImage");
        String newFileName = null;

        if(filePart != null && filePart.getSize() > 0){
            newFileName = new File(filePart.getSubmittedFileName()).getName();

            // Save uploaded file
            String uploadPath = getServletContext().getRealPath("") + File.separator + UPLOAD_DIR;
            File uploadDir = new File(uploadPath);
            if(!uploadDir.exists()) uploadDir.mkdir();

            File file = new File(uploadDir, newFileName);
            try(InputStream is = filePart.getInputStream()){
                Files.copy(is, file.toPath());
            }
        }

        try(Connection conn = DBConnection.getConnection()){
            String sql;
            if(newFileName != null){ // update image
                sql = "UPDATE news SET title=?, content=?, category_id=?, image=? WHERE id=?";
            } else { // keep old image
                sql = "UPDATE news SET title=?, content=?, category_id=? WHERE id=?";
            }

            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, title);
            ps.setString(2, content);
            if(categoryId > 0){
                ps.setInt(3, categoryId);
            } else {
                ps.setNull(3, java.sql.Types.INTEGER);
            }

            if(newFileName != null){
                ps.setString(4, newFileName);
                ps.setInt(5, id);
            } else {
                ps.setInt(4, id);
            }

            int row = ps.executeUpdate();
            ps.close();

            if(row > 0){
                response.sendRedirect("adminDashboard.jsp");
            } else {
                response.getWriter().println("Error updating news!");
            }

        } catch(Exception e){
            e.printStackTrace();
            response.getWriter().println("Database Error: " + e.getMessage());
        }
    }
}
