<%@ Page Title="Quản lý gói" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Plans.aspx.cs" Inherits="CloudCampus.AdminPlans" %>
<%@ Register Src="~/Admin/AdminNav.ascx" TagPrefix="uc" TagName="AdminNav" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Quản lý gói - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<uc:AdminNav runat="server" />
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
    <asp:Button ID="btnEditMode" runat="server" Text="Chỉnh sửa" CssClass="btn secondary btn-sm" OnClick="btnEditMode_Click" CausesValidation="false" />
    <asp:Button ID="btnCancelAll" runat="server" Text="Hủy thay đổi" CssClass="btn secondary btn-sm" Visible="false" OnClick="btnCancelAll_Click" CausesValidation="false" />
    <asp:Button ID="btnSaveAll" runat="server" Text="Lưu tất cả" CssClass="btn btn-sm" Visible="false" OnClick="btnSaveAll_Click" />
</div>

<div class="table-wrap"><asp:GridView ID="gv" runat="server" CssClass="data" AutoGenerateColumns="false"
 DataKeyNames="PlanId"><Columns>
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
        <asp:DropDownList ID="ddlCycle" runat="server" Enabled='<%# IsEditMode %>' SelectedValue='<%# CloudCampus.PlanPricing.NormalizeCycle(Eval("BillingCycle")) %>'
            style="width:auto;min-width:100px;margin:0;padding:5px 8px;font-size:13px">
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
        <asp:TextBox ID="txtPrice" runat="server" Enabled='<%# IsEditMode %>' Text='<%# Convert.ToDecimal(Eval("PricePerMonth")).ToString("0") %>'
            style="width:108px;margin:0;padding:5px 8px;font-size:13px" />
    </ItemTemplate>
</asp:TemplateField>
<asp:TemplateField HeaderText="Sale (%)">
    <ItemTemplate>
        <asp:TextBox ID="txtSale" runat="server" Enabled='<%# IsEditMode %>' Text='<%# CloudCampus.PlanPricing.ClampSale(Eval("SalePercent")).ToString() %>'
            TextMode="Number" style="width:68px;margin:0;padding:5px 8px;font-size:13px" />
    </ItemTemplate>
</asp:TemplateField>
<asp:TemplateField HeaderText="Giá sau Sale">
    <ItemTemplate>
        <strong><%# FormatSalePrice(Eval("PricePerMonth"), Eval("SalePercent"), Eval("BillingCycle")) %></strong>
    </ItemTemplate>
</asp:TemplateField>
<asp:TemplateField HeaderText="Trạng thái">
    <ItemTemplate>
        <asp:DropDownList ID="ddlStatus" runat="server" Enabled='<%# IsEditMode %>'
            SelectedValue='<%# CloudCampus.PlanPricing.NormalizePlanStatus(Eval("PlanStatus"), Eval("IsActive")) %>'
            style="width:auto;min-width:190px;margin:0;padding:5px 8px;font-size:13px">
            <asp:ListItem Value="Active" Text="Đang bán" />
            <asp:ListItem Value="Scheduled" Text="Sắp bán (đã lên lịch)" />
            <asp:ListItem Value="OutOfStock" Text="Hết hàng (chờ bổ sung)" />
            <asp:ListItem Value="Discontinued" Text="Ngừng bán" />
        </asp:DropDownList>
    </ItemTemplate>
</asp:TemplateField>
<asp:BoundField DataField="CreatedAt" HeaderText="Ngày tạo" DataFormatString="{0:dd/MM/yyyy}" />
<asp:TemplateField HeaderText="Thao tác"><ItemTemplate>
    <a class="btn secondary btn-sm" href='<%# "PlanDetail.aspx?id=" + Eval("PlanId") %>'>Chi tiết</a>
</ItemTemplate></asp:TemplateField>
</Columns></asp:GridView></div>
</asp:Content>
