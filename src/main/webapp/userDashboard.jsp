<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, util.DBConnection" %>
<%
    // Check user session
    if(session == null || session.getAttribute("userId") == null){
        response.sendRedirect("userLogin.jsp");
        return;
    }
    int userId = (Integer) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>User Dashboard - News Portal</title>
<style>
    body {font-family: Georgia, "Times New Roman", serif; margin:0; background:#fafafa; color:#222;}
    header {background:#b30000; color:white; padding:15px 30px; display:flex; justify-content:space-between; align-items:center;}
    header h1 {margin:0; font-size:26px; font-family:Arial, sans-serif;}
    header a {color:#ffe0e0; text-decoration:none; font-weight:bold;}
    header a:hover {text-decoration:underline;}

    .container {width:92%; max-width:1000px; margin:25px auto;}

    .news-article {background:white; border-bottom:2px solid #eee; padding:25px; margin-bottom:30px;}
    .news-article h2 {margin:0; font-size:28px; line-height:1.3; color:#111;}
    .news-meta {color:#777; font-size:13px; margin-top:5px; margin-bottom:15px; font-style:italic;}

    .news-article img {width:100%; max-height:400px; object-fit:cover; margin:15px 0; border-radius:4px;}
    .news-article p {line-height:1.7; font-size:16px; text-align:justify;}

    .interaction {margin-top:20px; padding-top:10px; border-top:1px solid #ddd;}
    .interaction button {background:#b30000; border:none; padding:7px 15px; border-radius:4px; cursor:pointer; color:white; font-size:14px;}
    .interaction button:hover {background:#800000;}

    textarea {width:100%; border:1px solid #ccc; border-radius:4px; padding:10px; margin-top:10px; resize:none; font-family:Arial;}
    .interaction form {margin-top:10px;}

    h4 {margin-top:25px; font-size:18px; border-left:5px solid #b30000; padding-left:10px; color:#b30000;}

    .comments, .reactions {margin-top:10px; border-top:1px solid #eee; padding-top:10px;}
    .comment-item, .reaction-item {margin-bottom:10px; padding-bottom:10px; border-bottom:1px solid #f1f1f1;}
    .comment-user {font-weight:bold; color:#333;}
    .comment-time {font-size:12px; color:#888;}
</style>
</head>
<body>

<header>
    <h1>📰 News Portal - Welcome <%=userName%></h1>
    <a href="UserLogoutServlet">Logout</a>
</header>

<div class="container">
<%
    try(Connection conn = DBConnection.getConnection()){
        String sql = "SELECT n.id, n.title, n.content, n.image, n.created_at, c.name AS categoryName " +
                     "FROM news n LEFT JOIN category c ON n.category_id=c.id ORDER BY n.id DESC";
        PreparedStatement ps = conn.prepareStatement(sql);
        ResultSet rs = ps.executeQuery();

        while(rs.next()){
            int newsId = rs.getInt("id");
            String title = rs.getString("title");
            String content = rs.getString("content");
            String img = rs.getString("image");
            String category = rs.getString("categoryName") != null ? rs.getString("categoryName") : "Uncategorized";
            Timestamp createdAt = rs.getTimestamp("created_at");

            // Count reactions
            int reactionCount = 0;
            PreparedStatement rps = conn.prepareStatement("SELECT COUNT(*) AS cnt FROM reactions WHERE news_id=?");
            rps.setInt(1, newsId);
            ResultSet rrs = rps.executeQuery();
            if(rrs.next()) reactionCount = rrs.getInt("cnt");
            rrs.close(); rps.close();
%>

<div class="news-article">
    <h2><%=title%></h2>
    <div class="news-meta">
        Category: <%=category%> | Published on <%=createdAt%> | 👍 Reactions: <%=reactionCount%>
    </div>
    <% if(img != null && !img.isEmpty()) { %>
        <img src="newsImages/<%=img%>" alt="<%=title%>">
    <% } %>
    <p><%=content%></p>

    <div class="interaction">
        <!-- Like Button -->
        <form action="AddReactionServlet" method="post">
            <input type="hidden" name="newsId" value="<%=newsId%>">
            <button type="submit" name="reaction" value="Like">👍 Like</button>
        </form>

        <!-- Comment Form -->
        <form action="AddCommentServlet" method="post">
            <input type="hidden" name="newsId" value="<%=newsId%>">
            <textarea name="comment" rows="3" placeholder="Write a comment..." required></textarea>
            <button type="submit">💬 Post Comment</button>
        </form>
    </div>

    <!-- Comments Section -->
    <div class="comments">
        <h4>Comments</h4>
        <%
            String cSql = "SELECT u.name AS userName, c.comment, c.created_at FROM comments c LEFT JOIN users u ON c.user_id=u.id WHERE c.news_id=? ORDER BY c.created_at DESC";
            PreparedStatement cps = conn.prepareStatement(cSql);
            cps.setInt(1, newsId);
            ResultSet crs = cps.executeQuery();
            while(crs.next()){
        %>
        <div class="comment-item">
            <span class="comment-user"><%=crs.getString("userName")%></span>:
            <%=crs.getString("comment")%>
            <div class="comment-time"><%=crs.getTimestamp("created_at")%></div>
        </div>
        <%
            }
            crs.close(); cps.close();
        %>
    </div>

    <!-- Reactions Section -->
    <div class="reactions">
        <h4>Reactions</h4>
        <%
            String rSql = "SELECT u.name AS userName, r.reaction, r.created_at FROM reactions r LEFT JOIN users u ON r.user_id=u.id WHERE r.news_id=? ORDER BY r.created_at DESC";
            PreparedStatement rps2 = conn.prepareStatement(rSql);
            rps2.setInt(1, newsId);
            ResultSet rrs2 = rps2.executeQuery();
            while(rrs2.next()){
        %>
        <div class="reaction-item">
            <span class="comment-user"><%=rrs2.getString("userName")%></span> reacted with <%=rrs2.getString("reaction")%>
            <div class="comment-time"><%=rrs2.getTimestamp("created_at")%></div>
        </div>
        <%
            }
            rrs2.close(); rps2.close();
        %>
    </div>
</div>

<%
        }
        rs.close(); ps.close();
    }catch(Exception e){ e.printStackTrace(); out.println("<p>Error loading news.</p>"); }
%>
</div>
</body>
</html>
