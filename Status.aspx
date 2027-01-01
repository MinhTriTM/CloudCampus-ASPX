<%@ Page Title="Trạng thái hệ thống" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Status.aspx.cs" Inherits="CloudCampus.SystemStatus" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Trạng thái hệ thống - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-head-row">
    <div class="page-head"><h2>Trạng thái hệ thống</h2></div>
    <span class="badge stopped" style="font-size:12px">Cập nhật: <asp:Label ID="lblCheckedAt" runat="server" /></span>
</div>
<asp:Panel ID="pnlMaintenance" runat="server" Visible="false" CssClass="warn-box">
<strong>⚠ Hệ thống đang bảo trì.</strong>
<asp:Label ID="lblMaintenanceMessage" runat="server" />
</asp:Panel>
<asp:Label ID="lblMsg" runat="server" Visible="false" CssClass="msg-info" />
<asp:Panel ID="pnlStatus" runat="server">
<div class="kpi-grid">
<div class="card kpi"><p class="kpi-label">Máy đang chạy</p>
<p class="kpi-value"><asp:Label ID="lblRunningMachines" runat="server" /></p></div>
<div class="card kpi"><p class="kpi-label">Node đang hoạt động</p>
<p class="kpi-value"><asp:Label ID="lblActiveNodes" runat="server" /> / <asp:Label ID="lblTotalNodes" runat="server" /></p></div>
</div>
<asp:Label ID="lblEmpty" runat="server" Visible="false" CssClass="msg-info"
 Text="Chưa có node nào trong cơ sở dữ liệu." />
<asp:Repeater ID="rptNodes" runat="server">
<ItemTemplate>
<div class="card">
<h3><%#: Eval("Name") %>
<span class="badge <%#: Eval("StatusClass") %>"><%#: Eval("StatusText") %></span></h3>
<p class="muted">Vị trí: <%#: Eval("LocationText") %> · Uptime (mô phỏng): <%#: Eval("UptimeSim") %></p>
<div class="chart">
<div class="bar-row"><span class="bar-label">CPU</span>
<span class="bar-track"><span class="bar-fill" style='width:<%# Eval("CpuPct") %>%'></span></span>
<span class="bar-value"><%#: Eval("CpuText") %></span></div>
<div class="bar-row"><span class="bar-label">RAM</span>
<span class="bar-track"><span class="bar-fill" style='width:<%# Eval("RamPct") %>%'></span></span>
<span class="bar-value"><%#: Eval("RamText") %></span></div>
<div class="bar-row"><span class="bar-label">SSD</span>
<span class="bar-track"><span class="bar-fill" style='width:<%# Eval("SsdPct") %>%'></span></span>
<span class="bar-value"><%#: Eval("SsdText") %></span></div>
<div class="bar-row"><span class="bar-label">GPU</span>
<span class="bar-track"><span class="bar-fill" style='width:<%# Eval("GpuPct") %>%'></span></span>
<span class="bar-value"><%#: Eval("GpuText") %></span></div>
</div>
</div>
</ItemTemplate>
</asp:Repeater>
</asp:Panel>
</asp:Content>
