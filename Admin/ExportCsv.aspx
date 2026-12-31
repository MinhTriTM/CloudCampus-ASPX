<%@ Page Title="Xuất CSV" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="ExportCsv.aspx.cs" Inherits="CloudCampus.AdminExportCsv" %>
<%@ Register Src="~/Admin/AdminNav.ascx" TagPrefix="uc" TagName="AdminNav" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Xuất CSV - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<uc:AdminNav runat="server" />
<div class="page-head"><h2>Xuất dữ liệu CSV</h2></div>
<div class="grid">
  <div class="card">
    <h3>Doanh thu theo tháng</h3>
    <asp:Button ID="btnRevenue" runat="server" CssClass="btn" Text="Tải CSV doanh thu"
        CommandArgument="revenue" OnCommand="btnExport_Command" />
  </div>
  <div class="card">
    <h3>Giao dịch ví</h3>
    <asp:Button ID="btnTransactions" runat="server" CssClass="btn" Text="Tải CSV giao dịch"
        CommandArgument="transactions" OnCommand="btnExport_Command" />
  </div>
  <div class="card">
    <h3>Người dùng</h3>
    <asp:Button ID="btnUsers" runat="server" CssClass="btn" Text="Tải CSV người dùng"
        CommandArgument="users" OnCommand="btnExport_Command" />
  </div>
</div>
</asp:Content>
