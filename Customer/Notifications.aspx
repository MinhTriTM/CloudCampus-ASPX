<%@ Page Title="Thông báo" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Notifications.aspx.cs" Inherits="CloudCampus.CustomerNotifications" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Thông báo - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-head"><h2>Thông báo</h2>
<p>Máy sắp hết hạn, hóa đơn chưa thanh toán và ticket hỗ trợ có cập nhật — tổng hợp từ dữ liệu thật của tài khoản bạn.</p></div>
<asp:Label ID="lblEmpty" runat="server" Visible="false" CssClass="msg-info"
 Text="Chưa có thông báo nào. Mọi thứ đang ổn." />
<div class="notify-list"><asp:Literal ID="litNotifications" runat="server" /></div>
</asp:Content>
