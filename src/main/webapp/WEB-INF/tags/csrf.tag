<%@ tag language="java" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- CSRF Token generation tag --%>
<%
    // Generate a new Token if none exists in the Session
    if (session.getAttribute("csrf_token") == null) {
        session.setAttribute("csrf_token", java.util.UUID.randomUUID().toString().replace("-", ""));
    }
    String csrfToken = (String) session.getAttribute("csrf_token");
%>
<input type="hidden" name="csrf_token" value="<%= csrfToken %>" />
