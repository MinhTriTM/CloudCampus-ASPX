<%@ Page Title="Giám sát hệ thống" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Monitoring.aspx.cs" Inherits="CloudCampus.AdminMonitoring" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Giám sát hệ thống - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<nav class="subnav" aria-label="Điều hướng quản trị"><a href="Dashboard.aspx">Tổng quan</a><a href="Plans.aspx">Gói</a><a href="Nodes.aspx">Node</a><a href="Users.aspx">Người dùng</a><a href="Coupons.aspx">Mã giảm giá</a><a href="Reports.aspx">Báo cáo</a><a href="Monitoring.aspx" class="active">Giám sát</a></nav>
<div class="page-head"><h2>Giám sát hệ thống</h2>
<p>Mức dùng tài nguyên từng node, máy đang chạy và cảnh báo cần xử lý.
Số liệu lấy trực tiếp từ database tại thời điểm tải trang
(<asp:Label ID="lblCheckedAt" runat="server" />).</p></div>
<asp:Label ID="lblMsg" runat="server" Visible="false" />

<asp:Panel ID="pnlMain" runat="server">
<div class="kpi-grid">
<div class="kpi kpi-teal"><p class="kpi-label">Máy đang chạy</p><p class="kpi-value"><asp:Label ID="lblRunning" runat="server" /></p></div>
<div class="kpi kpi-amber"><p class="kpi-label">Máy đang tắt / tạm ngưng</p><p class="kpi-value"><asp:Label ID="lblStopped" runat="server" /></p></div>
<div class="kpi"><p class="kpi-label">Node đang hoạt động</p><p class="kpi-value"><asp:Label ID="lblNodes" runat="server" /></p></div>
<div class="kpi kpi-indigo"><p class="kpi-label">Cảnh báo</p><p class="kpi-value"><asp:Label ID="lblAlerts" runat="server" /></p></div>
</div>

<h3>Cảnh báo cần xử lý</h3>
<asp:Label ID="lblNoAlert" runat="server" Visible="false" CssClass="msg-ok"
 Text="Không có cảnh báo: mọi node dưới ngưỡng tài nguyên và không có máy sắp hết hạn." />
<div class="table-wrap"><asp:GridView ID="gvAlerts" runat="server" CssClass="data"
 AutoGenerateColumns="false"><Columns>
<asp:BoundField DataField="Level" HeaderText="Mức" HtmlEncode="true" />
<asp:BoundField DataField="Message" HeaderText="Nội dung" HtmlEncode="true" />
</Columns></asp:GridView></div>

<h3>Mức dùng tài nguyên node</h3>
<div class="table-wrap"><asp:GridView ID="gvNodes" runat="server" CssClass="data"
 AutoGenerateColumns="false"
 EmptyDataText="Chưa có node nào. Thêm node ở trang Node."><Columns>
<asp:BoundField DataField="Name" HeaderText="Node" HtmlEncode="true" />
<asp:BoundField DataField="LocationText" HeaderText="Vị trí" HtmlEncode="true" />
<asp:TemplateField HeaderText="Trạng thái"><ItemTemplate>
<span class="badge <%# Eval("StatusClass") %>"><%#: Eval("StatusText") %></span>
</ItemTemplate></asp:TemplateField>
<asp:BoundField DataField="CpuText" HeaderText="CPU" HtmlEncode="true" />
<asp:BoundField DataField="RamText" HeaderText="RAM" HtmlEncode="true" />
<asp:BoundField DataField="SsdText" HeaderText="SSD" HtmlEncode="true" />
<asp:BoundField DataField="GpuText" HeaderText="GPU" HtmlEncode="true" />
<asp:TemplateField HeaderText="Tải cao nhất"><ItemTemplate>
<span class="badge <%# Eval("LoadClass") %>"><%# Eval("MaxPct") %>%</span>
</ItemTemplate></asp:TemplateField>
</Columns></asp:GridView></div>

<h3>Máy đang chạy (tối đa 50 máy mới nhất)</h3>
<div class="table-wrap"><asp:GridView ID="gvMachines" runat="server" CssClass="data"
 AutoGenerateColumns="false"
 EmptyDataText="Hiện không có máy nào đang chạy."><Columns>
<asp:BoundField DataField="VmId" HeaderText="#" />
<asp:BoundField DataField="PlanName" HeaderText="Gói" HtmlEncode="true" />
<asp:BoundField DataField="OwnerEmail" HeaderText="Chủ máy" HtmlEncode="true" />
<asp:BoundField DataField="NodeName" HeaderText="Node" HtmlEncode="true" />
<asp:BoundField DataField="OsName" HeaderText="HĐH" HtmlEncode="true" />
<asp:BoundField DataField="IpAddress" HeaderText="IP" HtmlEncode="true" NullDisplayText="chưa cấp" />
<asp:BoundField DataField="ExpireAt" HeaderText="Hết hạn" DataFormatString="{0:dd/MM/yyyy HH:mm}" HtmlEncode="true" />
</Columns></asp:GridView></div>
</asp:Panel>
</asp:Content>
