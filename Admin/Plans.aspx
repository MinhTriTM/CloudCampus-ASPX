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

<div style="display:flex;justify-content:flex-end;align-items:center;gap:8px;margin-bottom:10px;flex-wrap:wrap">
    <asp:Button ID="btnCancelAll" runat="server" Text="Hủy thay đổi" CssClass="btn secondary btn-sm" OnClick="btnCancelAll_Click" CausesValidation="false" />
    <asp:Button ID="btnSaveAll" runat="server" Text="Lưu tất cả" CssClass="btn btn-sm" OnClick="btnSaveAll_Click" />
</div>

<div class="table-wrap"><asp:GridView ID="gv" runat="server" CssClass="data" AutoGenerateColumns="false"
 DataKeyNames="PlanId" OnRowDeleting="gv_RowDeleting"><Columns>
<asp:TemplateField HeaderText="Mã gói">
    <ItemTemplate>
        <code class="mono"><%# CloudCampus.EntityCode.PlanCode(Eval("PlanId")) %></code>
    </ItemTemplate>
</asp:TemplateField>
<asp:TemplateField HeaderText="Tên gói">
    <ItemTemplate>
        <a href='<%# "PlanDetail.aspx?id=" + Eval("PlanId") %>' style="font-weight:700;color:var(--on-surface);text-decoration:none">
            <%# HttpUtility.HtmlEncode(Eval("Name")) %>
        </a>
    </ItemTemplate>
</asp:TemplateField>
<asp:BoundField DataField="Category" HeaderText="Loại" HtmlEncode="true" />
<asp:TemplateField HeaderText="Chu kỳ">
    <ItemTemplate>
        <asp:DropDownList ID="ddlCycle" runat="server" SelectedValue='<%# CloudCampus.PlanPricing.NormalizeCycle(Eval("BillingCycle")) %>'
            style="width:auto;min-width:105px;margin:0;padding:5px 8px;font-size:13px">
            <asp:ListItem Value="Monthly" Text="Tháng" />
            <asp:ListItem Value="Yearly" Text="Năm" />
        </asp:DropDownList>
    </ItemTemplate>
</asp:TemplateField>
<asp:BoundField DataField="CpuCores" HeaderText="CPU" />
<asp:BoundField DataField="RamGb" HeaderText="RAM" />
<asp:BoundField DataField="SsdGb" HeaderText="SSD" />
<asp:BoundField DataField="GpuCount" HeaderText="GPU" />
<asp:TemplateField HeaderText="Giá gốc (đ)">
    <ItemTemplate>
        <asp:TextBox ID="txtPrice" runat="server" Text='<%# Convert.ToDecimal(Eval("PricePerMonth")).ToString("0") %>'
            style="width:110px;margin:0;padding:5px 8px;font-size:13px" />
    </ItemTemplate>
</asp:TemplateField>
<asp:TemplateField HeaderText="Sale (%)">
    <ItemTemplate>
        <asp:TextBox ID="txtSale" runat="server" Text='<%# CloudCampus.PlanPricing.ClampSale(Eval("SalePercent")).ToString() %>'
            TextMode="Number" style="width:72px;margin:0;padding:5px 8px;font-size:13px" />
    </ItemTemplate>
</asp:TemplateField>
<asp:TemplateField HeaderText="Giá sau Sale">
    <ItemTemplate>
        <strong><%# FormatSalePrice(Eval("PricePerMonth"), Eval("SalePercent"), Eval("BillingCycle")) %></strong>
    </ItemTemplate>
</asp:TemplateField>
<asp:TemplateField HeaderText="Trạng thái">
    <ItemTemplate>
        <asp:CheckBox ID="chkActive" runat="server" Checked='<%# Convert.ToBoolean(Eval("IsActive")) %>' />
        <span class="badge <%# Convert.ToBoolean(Eval("IsActive")) ? "running" : "stopped" %>" style="margin-left:4px">
            <%# Convert.ToBoolean(Eval("IsActive")) ? "Đang bán" : "Ngừng bán" %>
        </span>
    </ItemTemplate>
</asp:TemplateField>
<asp:BoundField DataField="CreatedAt" HeaderText="Ngày tạo" DataFormatString="{0:dd/MM/yyyy}" />
<asp:TemplateField HeaderText="Thao tác"><ItemTemplate>
    <a class="btn secondary btn-sm" href='<%# "PlanDetail.aspx?id=" + Eval("PlanId") %>'>Chi tiết</a>
    <asp:Button runat="server" Text='<%# Convert.ToBoolean(Eval("IsActive")) ? "Ngừng bán" : "Mở bán" %>'
        CssClass='<%# Convert.ToBoolean(Eval("IsActive")) ? "btn ghost btn-sm" : "btn secondary btn-sm" %>'
        CommandName="Delete" />
</ItemTemplate></asp:TemplateField>
</Columns></asp:GridView></div>
</asp:Content>
