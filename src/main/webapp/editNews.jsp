<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, util.DBConnection" %>
<%
    if(session == null || session.getAttribute("adminUser") == null){
        response.sendRedirect("adminLogin.jsp");
        return;
    }

    String newsId = request.getParameter("id");
    if(newsId == null){
        response.sendRedirect("adminDashboard.jsp");
        return;
    }

    String title = "", content = "", image = "";
    int category_id = 0;

    try(Connection conn = DBConnection.getConnection()){
        PreparedStatement ps = conn.prepareStatement("SELECT * FROM news WHERE id=?");
        ps.setInt(1, Integer.parseInt(newsId));
        ResultSet rs = ps.executeQuery();
        if(rs.next()){
            title = rs.getString("title");
            content = rs.getString("content");
            category_id = rs.getInt("category_id");
            image = rs.getString("image");
        } else {
            response.sendRedirect("adminDashboard.jsp");
        }
        rs.close();
        ps.close();
    }catch(Exception e){ e.printStackTrace(); }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Edit News</title>
    <style>
        body {font-family: Arial; background:#f5f5f5; margin:0; padding:0;}
        .container {width:400px; margin:50px auto; background:white; padding:20px; border-radius:10px; box-shadow:0 4px 10px rgba(0,0,0,0.2);}
        input, select, textarea {width:100%; padding:10px; margin:10px 0; border-radius:6px; border:1px solid #ccc;}
        button {padding:10px 15px; background:#007BFF; color:white; border:none; border-radius:6px; cursor:pointer;}
        button:hover {background:#0056b3;}
        a {display:block; margin-top:10px; color:#007BFF; text-decoration:none;}
        img {max-width:100%; margin-top:10px; border-radius:6px;}
    </style>
</head>
<body>
<div class="container">
    <h2>Edit News</h2>
    <form action="EditNewsServlet" method="post" enctype="multipart/form-data">
        <input type="hidden" name="id" value="<%=newsId%>">
        
        <label>Title</label>
        <input type="text" name="title" value="<%=title%>" required>
        
        <label>Content</label>
        <textarea name="content" rows="6" required><%=content%></textarea>
        
        <label>Category</label>
        <select name="category_id" required>
            <option value="">-- Select Category --</option>
            <%
                try(Connection conn = DBConnection.getConnection()){
                    PreparedStatement ps = conn.prepareStatement("SELECT * FROM category");
                    ResultSet rs = ps.executeQuery();
                    while(rs.next()){
                        int cid = rs.getInt("id");
                        String cname = rs.getString("name");
            %>
            <option value="<%=cid%>" <%= (cid==category_id) ? "selected" : "" %>><%=cname%></option>
            <%
                    }
                    rs.close(); ps.close();
                }catch(Exception e){ e.printStackTrace(); }
            %>
        </select>

        <label>Current Image</label>
        <% if(image != null && !image.isEmpty()){ %>
            <img src="newsImages/<%=image%>" alt="News Image">
        <% } else { %>
            <p>No image uploaded</p>
        <% } %>

        <label>Change Image (optional)</label>
        <input type="file" name="newsImage" accept="image/*">

        <button type="submit">Update News</button>
    </form>
    <a href="adminDashboard.jsp">← Back to Dashboard</a>
</div>
</body>
</html>
