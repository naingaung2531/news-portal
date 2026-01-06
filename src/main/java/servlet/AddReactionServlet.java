package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import util.DBConnection;

@WebServlet("/AddReactionServlet")
public class AddReactionServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if(session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("userLogin.jsp");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");
        int newsId = Integer.parseInt(request.getParameter("newsId"));
        String reaction = request.getParameter("reaction");

        if(reaction == null || reaction.trim().isEmpty()) {
            response.sendRedirect("userDashboard.jsp");
            return;
        }

        try (Connection conn = DBConnection.getConnection()) {

            // Optional: prevent duplicate reactions by the same user on same news
            String checkSql = "SELECT id FROM reactions WHERE user_id=? AND news_id=? AND reaction=?";
            PreparedStatement checkPs = conn.prepareStatement(checkSql);
            checkPs.setInt(1, userId);
            checkPs.setInt(2, newsId);
            checkPs.setString(3, reaction);
            ResultSet checkRs = checkPs.executeQuery();

            if(!checkRs.next()) { // only insert if not already reacted with same type
                String sql = "INSERT INTO reactions(news_id, user_id, reaction, created_at) VALUES (?, ?, ?, NOW())";
                PreparedStatement ps = conn.prepareStatement(sql);
                ps.setInt(1, newsId);
                ps.setInt(2, userId);
                ps.setString(3, reaction);
                ps.executeUpdate();
                ps.close();
            }

            checkRs.close();
            checkPs.close();

        } catch(Exception e) {
            e.printStackTrace();
        }

        response.sendRedirect("userDashboard.jsp");
    }
}
