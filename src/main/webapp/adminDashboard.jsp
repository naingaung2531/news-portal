<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, util.DBConnection" %>
<%
    if(session == null || session.getAttribute("adminUser") == null){
        response.sendRedirect("adminLogin.jsp");
        return;
    }
    String adminUser = (String) session.getAttribute("adminUser");

    int newsCount = 0, commentCount = 0, reactionCount = 0;
    try(Connection conn = DBConnection.getConnection()){
        Statement stmt = conn.createStatement();

        // Total news
        ResultSet rs = stmt.executeQuery("SELECT COUNT(*) AS cnt FROM news");
        if(rs.next()) newsCount = rs.getInt("cnt");

        // Total comments
        rs = stmt.executeQuery("SELECT COUNT(*) AS cnt FROM comments");
        if(rs.next()) commentCount = rs.getInt("cnt");

        // Total reactions
        rs = stmt.executeQuery("SELECT COUNT(*) AS cnt FROM reactions");
        if(rs.next()) reactionCount = rs.getInt("cnt");

        rs.close();
        stmt.close();
    } catch(Exception e){ e.printStackTrace(); }
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Admin Dashboard</title>
<style>
body{font-family:Arial;margin:0;padding:0;background:#f5f5f5;}
header{background:#007BFF;color:white;padding:15px;text-align:center;}
.container{width:90%;margin:20px auto;}
.card{background:white;padding:20px;margin-bottom:20px;border-radius:8px;box-shadow:0px 4px 10px rgba(0,0,0,0.1);}
.card h2{margin-top:0;}
a.button{display:inline-block;padding:8px 15px;background:#007BFF;color:white;text-decoration:none;border-radius:6px;margin:5px 0;}
a.button:hover{background:#0056b3;}
table{width:100%;border-collapse:collapse;margin-top:10px;}
table, th, td{border:1px solid #ddd;}
th, td{padding:10px;text-align:left;}
th{background:#007BFF;color:white;}
.stats {display:flex; gap:20px; margin-bottom:20px;}
.stat-card {flex:1;color:white;padding:15px;border-radius:8px;text-align:center;}
.news-stat{background:#007BFF;} .comment-stat{background:#28a745;} .reaction-stat{background:#ffc107;color:#000;}
</style>
</head>
<body>

<header>
<h1>Admin Dashboard</h1>
<p>Welcome, <%=adminUser%> | <a href="AdminLogoutServlet" style="color:white;text-decoration:underline;">Logout</a></p>
</header>

<div class="container">

<!-- Stats -->
<div class="stats">
    <div class="stat-card news-stat">
        <h2><%=newsCount%></h2>
        <p>Total News</p>
    </div>
    <div class="stat-card comment-stat">
        <h2><%=commentCount%></h2>
        <p>Total Comments</p>
    </div>
    <div class="stat-card reaction-stat">
        <h2><%=reactionCount%></h2>
        <p>Total Reactions</p>
    </div>
</div>

<!-- News CRUD Table -->
<div class="card">
<h2>Manage News</h2>
<a class="button" href="addNews.jsp">Add News</a>
<table>
<tr>
<th>ID</th><th>Title</th><th>Content</th><th>Image</th><th>Category</th><th>Created At</th><th>Actions</th>
</tr>
<%
    try(Connection conn = DBConnection.getConnection()){
        String sql = "SELECT n.id, n.title, n.content, n.image, n.created_at, c.name AS categoryName " +
                     "FROM news n LEFT JOIN category c ON n.category_id=c.id ORDER BY n.id DESC";
        PreparedStatement ps = conn.prepareStatement(sql);
        ResultSet rs = ps.executeQuery();
        while(rs.next()){
%>
<tr>
<td><%=rs.getInt("id")%></td>
<td><%=rs.getString("title")%></td>
<td><%=rs.getString("content")%></td>
<td><%
    String img = rs.getString("image");
    if(img!=null && !img.isEmpty()){ %>
    <img src="newsImages/<%=img%>" style="width:80px;height:50px;object-fit:cover;">
<% } else { out.print("No Image"); } %></td>
<td><%=rs.getString("categoryName")!=null?rs.getString("categoryName"):"Uncategorized"%></td>
<td><%=rs.getTimestamp("created_at")%></td>
<td>
<a class="button" href="editNews.jsp?id=<%=rs.getInt("id")%>">Edit</a>
<a class="button" href="DeleteNewsServlet?id=<%=rs.getInt("id")%>">Delete</a>
</td>
</tr>
<%
        }
        rs.close(); ps.close();
    } catch(Exception e){ e.printStackTrace(); }
%>
</table>
</div>

<!-- Reactions Table -->
<div class="card">
<h2>User Reactions</h2>
<table>
<tr>
<th>ID</th><th>News Title</th><th>User</th><th>Reaction</th><th>Created At</th>
</tr>
<%
    try(Connection conn = DBConnection.getConnection()){
        String sql = "SELECT r.id, r.reaction, r.created_at, u.name AS userName, n.title AS newsTitle " +
                     "FROM reactions r LEFT JOIN users u ON r.user_id=u.id LEFT JOIN news n ON r.news_id=n.id " +
                     "ORDER BY r.created_at DESC";
        PreparedStatement ps = conn.prepareStatement(sql);
        ResultSet rs = ps.executeQuery();
        while(rs.next()){
%>
<tr>
<td><%=rs.getInt("id")%></td>
<td><%=rs.getString("newsTitle")%></td>
<td><%=rs.getString("userName")%></td>
<td><%=rs.getString("reaction")%></td>
<td><%=rs.getTimestamp("created_at")%></td>
</tr>
<%
        }
        rs.close(); ps.close();
    } catch(Exception e){ e.printStackTrace(); }
%>
</table>
</div>

<!-- Comments Table -->
<div class="card">
<h2>User Comments</h2>
<table>
<tr>
<th>ID</th><th>News Title</th><th>User</th><th>Comment</th><th>Created At</th>
</tr>
<%
    try(Connection conn = DBConnection.getConnection()){
        String sql = "SELECT c.id, c.comment, c.created_at, u.name AS userName, n.title AS newsTitle " +
                     "FROM comments c LEFT JOIN users u ON c.user_id=u.id LEFT JOIN news n ON c.news_id=n.id " +
                     "ORDER BY c.created_at DESC";
        PreparedStatement ps = conn.prepareStatement(sql);
        ResultSet rs = ps.executeQuery();
        while(rs.next()){
%>
<tr>
<td><%=rs.getInt("id")%></td>
<td><%=rs.getString("newsTitle")%></td>
<td><%=rs.getString("userName")%></td>
<td><%=rs.getString("comment")%></td>
<td><%=rs.getTimestamp("created_at")%></td>
</tr>
<%
        }
        rs.close(); ps.close();
    } catch(Exception e){ e.printStackTrace(); }
%>
</table>
</div>

</div>
</body>
</html>
