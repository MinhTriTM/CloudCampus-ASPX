<%@ Page Title="Không tìm thấy trang" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">404 - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="error-hero">
<p class="code grad-text">404</p>
<h2>Trang bạn tìm không tồn tại</h2>
<p>Đường dẫn có thể đã đổi hoặc máy ảo này đã trôi đi nơi khác.
Quay về trang chủ để xem bảng giá và các gói dịch vụ nhé.</p>
<a class="btn" href="/Default.aspx">Về trang chủ</a>
<a class="btn secondary" href="/Customer/Plans.aspx">Xem gói dịch vụ</a>
</div>
</asp:Content>
