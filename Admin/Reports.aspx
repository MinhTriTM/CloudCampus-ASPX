<%@ Page Title="Báo cáo" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Reports.aspx.cs" Inherits="CloudCampus.AdminReports" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Báo cáo - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<nav class="subnav"><a href="Dashboard.aspx">Tổng quan</a><a href="Plans.aspx">Gói</a><a href="Nodes.aspx">Node</a><a href="Users.aspx">Người dùng</a><a href="Coupons.aspx">Mã giảm giá</a><a href="Reports.aspx" class="active">Báo cáo</a><a href="AuditLogs.aspx">Nhật ký</a></nav>
<div class="page-head"><h2>Báo cáo</h2>
<p>Doanh thu theo tháng, gói được thuê nhiều nhất và tỉ lệ sử dụng node.</p></div>
<h3>Doanh thu theo tháng</h3>
<div class="table-wrap"><asp:GridView ID="gvMonth" runat="server" CssClass="data" AutoGenerateColumns="false"><Columns>
<asp:BoundField DataField="Month" HeaderText="Tháng" />
<asp:BoundField DataField="Orders" HeaderText="Số hóa đơn" />
<asp:BoundField DataField="Revenue" HeaderText="Doanh thu" DataFormatString="{0:N0} đ" /></Columns></asp:GridView></div>
<h3>Gói được thuê nhiều nhất</h3>
<div class="table-wrap"><asp:GridView ID="gvPlan" runat="server" CssClass="data" AutoGenerateColumns="false"><Columns>
<asp:BoundField DataField="Name" HeaderText="Gói" HtmlEncode="true" />
<asp:BoundField DataField="Rentals" HeaderText="Lượt thuê" /></Columns></asp:GridView></div>
<h3>Tỉ lệ sử dụng node</h3>
<div class="table-wrap"><asp:GridView ID="gvNode" runat="server" CssClass="data" AutoGenerateColumns="false"><Columns>
<asp:BoundField DataField="Name" HeaderText="Node" HtmlEncode="true" />
<asp:BoundField DataField="CpuUsed" HeaderText="CPU dùng" />
<asp:BoundField DataField="CpuTotal" HeaderText="CPU tổng" />
<asp:BoundField DataField="GpuUsed" HeaderText="GPU dùng" />
<asp:BoundField DataField="GpuTotal" HeaderText="GPU tổng" /></Columns></asp:GridView></div>
</asp:Content>
