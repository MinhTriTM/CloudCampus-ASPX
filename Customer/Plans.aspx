<%@ Page Title="Gói dịch vụ" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Plans.aspx.cs" Inherits="CloudCampus.CustomerPlans" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Gói dịch vụ - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-head"><h2>Gói dịch vụ</h2>
<p>VPS, GPU train AI theo giờ, lưu trữ và gói API — giá sinh viên, trừ trực tiếp vào ví.</p></div>
<asp:Label ID="lblMsg" runat="server" Visible="false" />
<div class="filter-bar">
<div class="field"><label>Tìm kiếm</label>
<asp:TextBox ID="txtSearch" runat="server" placeholder="Ví dụ: GPU, VPS..." /></div>
<div class="field"><label>Lọc loại</label>
<asp:DropDownList ID="ddlCategory" runat="server">
<asp:ListItem Value="">Tất cả</asp:ListItem><asp:ListItem>VPS</asp:ListItem>
<asp:ListItem>GPU</asp:ListItem><asp:ListItem>Storage</asp:ListItem><asp:ListItem>API</asp:ListItem>
</asp:DropDownList></div>
<asp:Button ID="btnSearch" runat="server" Text="Tìm" CssClass="btn secondary" OnClick="btnSearch_Click" />
</div>
<div class="grid"><asp:Repeater ID="rptPlans" runat="server" OnItemCommand="rptPlans_ItemCommand"><ItemTemplate>
<div class="card plan-card"><%# SlotBadge(Container.DataItem) %><h3><%# HttpUtility.HtmlEncode(Eval("Name")) %></h3>
<div class="spec-chips"><span><%# Eval("CpuCores") %> CPU</span><span><%# Eval("RamGb") %> GB RAM</span><span><%# Eval("SsdGb") %> GB SSD</span><span><%# Eval("GpuCount") %> GPU</span></div>
<p><%# HttpUtility.HtmlEncode(Eval("Description")) %></p>
<p class="price"><%# string.Format("{0:N0} đ/tháng", Eval("PricePerMonth")) %></p>
<p class="spec"><%# string.Format("{0:N0} đ/giờ", Eval("PricePerHour")) %></p>
<p class="term-prices"><%# TermPrices(Container.DataItem) %></p>
<div class="plan-actions">
<asp:TextBox ID="txtMonths" runat="server" Text="1" TextMode="Number" Width="70" /> tháng
<asp:TextBox ID="txtCoupon" runat="server" placeholder="Mã giảm giá" Width="130" />
<asp:Button ID="btnRent" runat="server" Text="Thuê ngay" CssClass="btn" CommandName="Rent" CommandArgument='<%# Eval("PlanId") %>' Enabled='<%# HasSlot(Container.DataItem) %>' />
</div>
</div></ItemTemplate></asp:Repeater></div>
</asp:Content>
