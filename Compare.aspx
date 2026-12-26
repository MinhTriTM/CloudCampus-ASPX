<%@ Page Title="So sánh gói" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Compare.aspx.cs" Inherits="CloudCampus.Compare" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">So sánh gói - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-head"><h2>So sánh gói dịch vụ</h2>
<p>Toàn bộ gói đang mở bán, lấy trực tiếp từ cơ sở dữ liệu. GPU tính theo giờ là chính,
các gói khác tính theo tháng.</p></div>
<asp:Label ID="lblMsg" runat="server" Visible="false" CssClass="msg-info" />
<div class="filter-bar">
<div class="field"><label>Lọc loại</label>
<asp:DropDownList ID="ddlCategory" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlCategory_SelectedIndexChanged">
<asp:ListItem Value="">Tất cả</asp:ListItem><asp:ListItem>VPS</asp:ListItem>
<asp:ListItem>GPU</asp:ListItem><asp:ListItem>Storage</asp:ListItem><asp:ListItem>API</asp:ListItem>
</asp:DropDownList></div>
<a class="btn" href="/Customer/Plans.aspx">Thuê ngay</a>
</div>
<div class="table-wrap"><asp:GridView ID="gv" runat="server" CssClass="data" AutoGenerateColumns="false"
 EmptyDataText="Chưa có gói nào thuộc loại này."><Columns>
<asp:BoundField DataField="Name" HeaderText="Gói" HtmlEncode="true" />
<asp:BoundField DataField="Category" HeaderText="Loại" HtmlEncode="true" />
<asp:BoundField DataField="CpuCores" HeaderText="vCPU" />
<asp:BoundField DataField="RamGb" HeaderText="RAM (GB)" />
<asp:BoundField DataField="SsdGb" HeaderText="SSD (GB)" />
<asp:BoundField DataField="GpuCount" HeaderText="GPU" />
<asp:BoundField DataField="PricePerHour" HeaderText="Giá/giờ" DataFormatString="{0:N0} đ" />
<asp:BoundField DataField="PricePerMonth" HeaderText="Giá/tháng" DataFormatString="{0:N0} đ" />
<asp:BoundField DataField="Description" HeaderText="Mô tả" HtmlEncode="true" />
</Columns></asp:GridView></div>
</asp:Content>
