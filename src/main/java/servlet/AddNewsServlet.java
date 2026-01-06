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
import java.nio.file.Path;
import java.nio.file.Files;
import java.sql.Connection;
import java.sql.PreparedStatement;



@WebServlet("/AddNewsServlet")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024, // 1MB
    maxFileSize = 5 * 1024 * 1024,   // 5MB
    maxRequestSize = 10 * 1024 * 1024 // 10MB
)
public class AddNewsServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    // Folder where images will be saved
    private static final String UPLOAD_DIR = "newsImages";

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if(session == null || session.getAttribute("adminUser") == null){
            response.sendRedirect("adminLogin.jsp");
            return;
        }

        request.setCharacterEncoding("UTF-8");

        String title = request.getParameter("title");
        String content = request.getParameter("content");
        String categoryIdStr = request.getParameter("category_id");
        int categoryId = (categoryIdStr != null && !categoryIdStr.isEmpty()) ? Integer.parseInt(categoryIdStr) : 0;

        Part filePart = request.getPart("newsImage"); // Retrieves <input type="file" name="newsImage">
        String fileName = null;

        if(filePart != null && filePart.getSize() > 0){
            // Get file name
            fileName = Path.of(filePart.getSubmittedFileName()).getFileName().toString();

            // Get absolute path to upload folder
            String uploadPath = getServletContext().getRealPath("") + File.separator + UPLOAD_DIR;
            File uploadDir = new File(uploadPath);
            if (!uploadDir.exists()) uploadDir.mkdir();

            // Save the file
            File file = new File(uploadDir, fileName);
            try (InputStream is = filePart.getInputStream()) {
                Files.copy(is, file.toPath());
            }
        }

        // Insert news into database
        try (Connection conn = DBConnection.getConnection()){
            String sql = "INSERT INTO news(title, content, category_id, image) VALUES(?,?,?,?)";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, title);
            ps.setString(2, content);
            if(categoryId > 0){
                ps.setInt(3, categoryId);
            } else {
                ps.setNull(3, java.sql.Types.INTEGER);
            }
            ps.setString(4, fileName); // store image file name in DB
            int row = ps.executeUpdate();
            ps.close();

            if(row > 0){
                response.sendRedirect("adminDashboard.jsp");
            } else {
                response.getWriter().println("Error adding news!");
            }

        } catch(Exception e){
            e.printStackTrace();
            response.getWriter().println("Database Error: " + e.getMessage());
        }
    }
}
