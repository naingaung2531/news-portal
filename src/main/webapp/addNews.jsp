<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, util.DBConnection" %>
<%
    if(session == null || session.getAttribute("adminUser") == null){
        response.sendRedirect("adminLogin.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Add News</title>
    <style>
        body {font-family: Arial; background:#f5f5f5; margin:0; padding:0;}
        .container {width:400px; margin:50px auto; background:white; padding:20px; border-radius:10px; box-shadow:0 4px 10px rgba(0,0,0,0.2);}
        input, select, textarea {width:100%; padding:10px; margin:10px 0; border-radius:6px; border:1px solid #ccc;}
        button {padding:10px 15px; background:#007BFF; color:white; border:none; border-radius:6px; cursor:pointer;}
        button:hover {background:#0056b3;}
        a {display:block; margin-top:10px; color:#007BFF; text-decoration:none;}
    </style>
</head>
<body>
<div class="container">
    <h2>Add News</h2>
    <!-- enctype="multipart/form-data" is required for file upload -->
    <form action="AddNewsServlet" method="post" enctype="multipart/form-data">
        <label>Title</label>
        <input type="text" name="title" required>
        
        <label>Content</label>
        <textarea name="content" rows="6" required></textarea>
        
        <label>Category</label>
        <select name="category_id" required>
            <option value="">-- Select Category --</option>
            <%
                try(Connection conn = DBConnection.getConnection()){
                    PreparedStatement ps = conn.prepareStatement("SELECT * FROM category");
                    ResultSet rs = ps.executeQuery();
                    while(rs.next()){
            %>
            <option value="<%=rs.getInt("id")%>"><%=rs.getString("name")%></option>
            <%
                    }
                    rs.close(); ps.close();
                }catch(Exception e){ e.printStackTrace(); }
            %>
        </select>

        <label>Image</label>
        <input type="file" name="newsImage" accept="image/*">

        <button type="submit">Add News</button>
    </form>
    <a href="adminDashboard.jsp">← Back to Dashboard</a>
</div>
</body>
</html>
