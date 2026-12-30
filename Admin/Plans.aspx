<%@ Page Title="Quản lý gói" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Plans.aspx.cs" Inherits="CloudCampus.AdminPlans" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Quản lý gói - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<nav class="subnav" aria-label="Điều hướng quản trị"><a href="Dashboard.aspx">Tổng quan</a><a href="Plans.aspx" class="active">Gói</a><a href="Nodes.aspx">Node</a><a href="Users.aspx">Người dùng</a><a href="Coupons.aspx">Mã giảm giá</a><a href="Reports.aspx">Báo cáo</a></nav>
<div class="page-head-row">
    <div class="page-head">
        <h2>Quản lý gói dịch vụ</h2>
    </div>
    <div class="page-actions">
        <a class="btn" href="PlanAdd.aspx">+ Thêm gói mới</a>
    </div>
</div>
<asp:Label ID="lblMsg" runat="server" Visible="false" />

<div class="table-wrap"><asp:GridView ID="gv" runat="server" CssClass="data" AutoGenerateColumns="false"
 DataKeyNames="PlanId" OnRowDeleting="gv_RowDeleting"><Columns>
<asp:BoundField DataField="PlanId" HeaderText="ID" ReadOnly="true" />
<asp:TemplateField HeaderText="Tên gói">
    <ItemTemplate>
        <a href='<%# "PlanDetail.aspx?id=" + Eval("PlanId") %>' style="font-weight:700;color:var(--on-surface);text-decoration:none">
            <%# HttpUtility.HtmlEncode(Eval("Name")) %>
        </a>
    </ItemTemplate>
</asp:TemplateField>
<asp:BoundField DataField="Category" HeaderText="Loại" HtmlEncode="true" />
<asp:BoundField DataField="BillingCycle" HeaderText="Chu kỳ" HtmlEncode="true" />
<asp:BoundField DataField="CpuCores" HeaderText="CPU" />
<asp:BoundField DataField="RamGb" HeaderText="RAM" />
<asp:BoundField DataField="SsdGb" HeaderText="SSD" />
<asp:BoundField DataField="GpuCount" HeaderText="GPU" />
<asp:BoundField DataField="PricePerMonth" HeaderText="Giá gốc" DataFormatString="{0:N0} đ" />
<asp:BoundField DataField="SalePercent" HeaderText="Sale (%)" />
<asp:TemplateField HeaderText="Giá sau Sale">
    <ItemTemplate>
        <strong><%# FormatSalePrice(Eval("PricePerMonth"), Eval("SalePercent"), Eval("BillingCycle")) %></strong>
    </ItemTemplate>
</asp:TemplateField>
<asp:CheckBoxField DataField="IsActive" HeaderText="Đang bán" />
<asp:TemplateField HeaderText="Thao tác"><ItemTemplate>
    <a class="btn secondary btn-sm" href='<%# "PlanDetail.aspx?id=" + Eval("PlanId") %>'>Chi tiết</a>
    <asp:Button runat="server" Text="Xóa" CssClass="btn danger btn-sm" CommandName="Delete"
        OnClientClick="return confirm('Xác nhận xóa gói dịch vụ này?');" />
</ItemTemplate></asp:TemplateField>
</Columns></asp:GridView></div>
</asp:Content>
