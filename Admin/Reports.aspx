<%@ Page Title="Báo cáo" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Reports.aspx.cs" Inherits="CloudCampus.AdminReports" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Báo cáo - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<p><a href="Dashboard.aspx">Tổng quan</a> · <a href="Plans.aspx">Gói</a> ·
<a href="Nodes.aspx">Node</a> · <a href="Users.aspx">Người dùng</a> ·
<a href="Coupons.aspx">Mã giảm giá</a> · <a href="Reports.aspx">Báo cáo</a></p>
<h2>Báo cáo doanh thu theo tháng</h2>
<asp:GridView ID="gvMonth" runat="server" CssClass="data" AutoGenerateColumns="false"><Columns>
<asp:BoundField DataField="Month" HeaderText="Tháng" />
<asp:BoundField DataField="Orders" HeaderText="Số hóa đơn" />
<asp:BoundField DataField="Revenue" HeaderText="Doanh thu" DataFormatString="{0:N0} đ" /></Columns></asp:GridView>
<h2>Gói được thuê nhiều nhất</h2>
<asp:GridView ID="gvPlan" runat="server" CssClass="data" AutoGenerateColumns="false"><Columns>
<asp:BoundField DataField="Name" HeaderText="Gói" HtmlEncode="true" />
<asp:BoundField DataField="Rentals" HeaderText="Lượt thuê" /></Columns></asp:GridView>
<h2>Tỉ lệ sử dụng node</h2>
<asp:GridView ID="gvNode" runat="server" CssClass="data" AutoGenerateColumns="false"><Columns>
<asp:BoundField DataField="Name" HeaderText="Node" HtmlEncode="true" />
<asp:BoundField DataField="CpuUsed" HeaderText="CPU dùng" />
<asp:BoundField DataField="CpuTotal" HeaderText="CPU tổng" />
<asp:BoundField DataField="GpuUsed" HeaderText="GPU dùng" />
<asp:BoundField DataField="GpuTotal" HeaderText="GPU tổng" /></Columns></asp:GridView>
</asp:Content>
