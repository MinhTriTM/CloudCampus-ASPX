<%@ Page Title="Gói dịch vụ" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Plans.aspx.cs" Inherits="CloudCampus.CustomerPlans" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Gói dịch vụ - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">

<h2>Gói dịch vụ</h2>
<asp:Label ID="lblMsg" runat="server" Visible="false" />
<label>Tìm kiếm / lọc loại</label>
<asp:TextBox ID="txtSearch" runat="server" placeholder="Ví dụ: GPU, VPS..." />
<asp:DropDownList ID="ddlCategory" runat="server">
<asp:ListItem Value="">Tất cả</asp:ListItem><asp:ListItem>VPS</asp:ListItem>
<asp:ListItem>GPU</asp:ListItem><asp:ListItem>Storage</asp:ListItem><asp:ListItem>API</asp:ListItem>
</asp:DropDownList>
<asp:Button ID="btnSearch" runat="server" Text="Tìm" CssClass="btn secondary" OnClick="btnSearch_Click" />
<div class="grid"><asp:Repeater ID="rptPlans" runat="server" OnItemCommand="rptPlans_ItemCommand"><ItemTemplate>
<div class="card"><h3><%# HttpUtility.HtmlEncode(Eval("Name")) %></h3>
<p><%# Eval("CpuCores") %> CPU · <%# Eval("RamGb") %> GB RAM · <%# Eval("SsdGb") %> GB SSD · <%# Eval("GpuCount") %> GPU</p>
<p><%# HttpUtility.HtmlEncode(Eval("Description")) %></p>
<p class="price"><%# string.Format("{0:N0} đ/tháng", Eval("PricePerMonth")) %></p>
<p><%# string.Format("{0:N0} đ/giờ", Eval("PricePerHour")) %></p>
<asp:TextBox ID="txtMonths" runat="server" Text="1" TextMode="Number" Width="70" /> tháng
<asp:TextBox ID="txtCoupon" runat="server" placeholder="Mã giảm giá" Width="130" />
<asp:Button ID="btnRent" runat="server" Text="Thuê ngay" CssClass="btn" CommandName="Rent" CommandArgument='<%# Eval("PlanId") %>' />
</div></ItemTemplate></asp:Repeater></div>
</asp:Content>
