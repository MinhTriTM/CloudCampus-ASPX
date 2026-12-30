<%@ Page Title="Nhật ký hệ thống" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="AuditLogs.aspx.cs" Inherits="CloudCampus.AdminAuditLogs" %>
<%@ Register Src="~/Admin/AdminNav.ascx" TagPrefix="uc" TagName="AdminNav" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Nhật ký hệ thống - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<uc:AdminNav runat="server" />
<div class="page-head"><h2>Nhật ký hệ thống</h2></div>
<div class="filter-bar">
<div class="field"><label>Hành động chứa</label>
<asp:TextBox ID="txtAction" runat="server" MaxLength="100" placeholder="VD: Login, Deposit, Rent" /></div>
<div class="field"><label>Email người dùng</label>
<asp:TextBox ID="txtUserEmail" runat="server" MaxLength="120" placeholder="VD: user@cloudcampus.local" /></div>
<div class="field"><label>Địa chỉ IP</label>
<asp:TextBox ID="txtIp" runat="server" MaxLength="64" placeholder="VD: 127.0.0.1" /></div>
<asp:Button ID="btnFilter" runat="server" Text="Lọc" CssClass="btn secondary" OnClick="btnFilter_Click" />
</div>
<div class="cmd-log-win" role="region" aria-label="Nhật ký hệ thống dạng CMD">
    <div class="cmd-log-bar">
        <div class="cmd-log-dots" aria-hidden="true">
            <span class="dot-r"></span><span class="dot-y"></span><span class="dot-g"></span>
        </div>
        <span class="cmd-log-title"><asp:Label ID="lblCmdTitle" runat="server" /></span>
        <div class="no-print" style="display:inline-flex;align-items:center;gap:6px;flex-shrink:0">
            <asp:Button ID="btnExportCsv" runat="server" Text="Xuất CSV" CssClass="cc-tbl-btn" OnClick="btnExportCsv_Click" />
            <button type="button" class="cc-tbl-btn cc-tbl-btn-primary" onclick="window.print()">Xuất báo cáo</button>
            <span class="cmd-log-link" style="color:#94a3b8;margin-left:4px"><asp:Label ID="lblRowCount" runat="server" /></span>
        </div>
    </div>
    <div class="cmd-log-body" style="max-height:calc(100dvh - 290px)">
        <asp:Literal ID="litAuditCmd" runat="server" />
        <div class="cmd-log-prompt"><span>C:\CloudCampus\Logs&gt;</span> <span class="cmd-log-cursor" aria-hidden="true">_</span></div>
    </div>
</div>
</asp:Content>
