<%@ Page Title="Ứng dụng một chạm" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Marketplace.aspx.cs" Inherits="CloudCampus.CustomerMarketplace" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Ứng dụng một chạm - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-head"><h2>Marketplace — ứng dụng một chạm</h2>
<p>Cài nhanh ứng dụng phổ biến lên máy ảo của bạn (bản demo là mô phỏng:
hệ thống ghi nhật ký cài đặt, không chạy lệnh thật trên máy).</p></div>
<asp:Label ID="lblMsg" runat="server" Visible="false" />

<div class="card form-card">
<label>Cài lên máy</label>
<asp:DropDownList ID="ddlVm" runat="server" />
<p class="muted">Chỉ cài được lên máy đang chạy (Running) của chính bạn.
Chưa có máy? <a href="Plans.aspx">Thuê gói đầu tiên</a> · <a href="MyMachines.aspx">Máy của tôi</a></p>
</div>

<div class="grid">
<asp:Repeater ID="rptApps" runat="server" OnItemCommand="rptApps_ItemCommand"><ItemTemplate>
<div class="card">
<h3><%#: Eval("Name") %></h3>
<p><%#: Eval("Description") %></p>
<p class="muted">Nhóm: <%#: Eval("Category") %> · Cổng mặc định: <%#: Eval("Port") %> ·
Yêu cầu tối thiểu: <%#: Eval("Requirement") %></p>
<asp:Button runat="server" Text="Cài đặt (mô phỏng)" CssClass="btn"
 CommandName="Install" CommandArgument='<%# Eval("Key") %>'
 OnClientClick="return confirm('Cài ứng dụng này lên máy đã chọn? (mô phỏng)');" />
</div>
</ItemTemplate></asp:Repeater>
</div>

<h3>Lịch sử cài đặt gần đây</h3>
<div class="table-wrap"><asp:GridView ID="gvHistory" runat="server" CssClass="data"
 AutoGenerateColumns="false"
 EmptyDataText="Chưa cài ứng dụng nào. Chọn máy rồi bấm Cài đặt ở thẻ ứng dụng phía trên."><Columns>
<asp:BoundField DataField="CreatedAt" HeaderText="Thời gian" DataFormatString="{0:dd/MM/yyyy HH:mm}" HtmlEncode="true" />
<asp:BoundField DataField="Detail" HeaderText="Chi tiết" HtmlEncode="true" />
</Columns></asp:GridView></div>
</asp:Content>
