<%@ Page Title="Quản lý gói" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Plans.aspx.cs" Inherits="CloudCampus.AdminPlans" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Quản lý gói - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<nav class="subnav" aria-label="Điều hướng quản trị"><a href="Dashboard.aspx">Tổng quan</a><a href="Plans.aspx" class="active">Gói</a><a href="Nodes.aspx">Node</a><a href="Users.aspx">Người dùng</a><a href="Coupons.aspx">Mã giảm giá</a><a href="Reports.aspx">Báo cáo</a></nav>
<div class="page-head-row">
    <div class="page-head">
        <h2>Quản lý gói dịch vụ</h2>
        <p>Sửa trực tiếp chu kỳ (Tháng/Năm), giá gốc, % giảm giá (Sale) hoặc bấm <strong>+ Thêm gói mới</strong> để tạo gói.</p>
    </div>
    <div class="page-actions">
        <a class="btn" href="PlanAdd.aspx">+ Thêm gói mới</a>
    </div>
</div>
<asp:Label ID="lblMsg" runat="server" Visible="false" />

<div class="card" style="margin-bottom:16px">
    <h3 style="margin-top:0">Áp Sale (%) nhanh</h3>
    <div style="display:flex;align-items:flex-end;flex-wrap:wrap;gap:12px">
        <div style="min-width:210px">
            <label style="margin-top:0">Phạm vi áp dụng</label>
            <asp:DropDownList ID="ddlSaleTarget" runat="server" style="margin-bottom:0">
                <asp:ListItem Value="ALL_MONTHLY" Text="Tất cả Gói tháng" />
                <asp:ListItem Value="ALL_YEARLY" Text="Tất cả Gói năm" />
                <asp:ListItem Value="ALL" Text="Tất cả mọi gói" />
            </asp:DropDownList>
        </div>
        <div style="width:150px">
            <label style="margin-top:0">Mức Sale (0–90%)</label>
            <asp:TextBox ID="txtBulkSale" runat="server" Text="0" TextMode="Number" style="margin-bottom:0" />
        </div>
        <asp:Button ID="btnApplySale" runat="server" Text="Áp dụng Sale" CssClass="btn secondary" OnClick="btnApplySale_Click" style="margin:0" />
    </div>
    <p class="muted" style="margin:8px 0 0;font-size:12.5px">Giá gốc luôn được giữ nguyên — đặt về <strong>0%</strong> để hủy sale.</p>
</div>

<p>Bấm <strong>Sửa</strong> trên từng dòng để sửa trực tiếp <strong>Chu kỳ</strong>, <strong>Giá gốc</strong>, <strong>Sale (%)</strong>, rồi <strong>Lưu</strong> hoặc <strong>Hủy</strong>.</p>
<div class="table-wrap"><asp:GridView ID="gv" runat="server" CssClass="data" AutoGenerateColumns="false"
 DataKeyNames="PlanId" OnRowDeleting="gv_RowDeleting" OnRowEditing="gv_RowEditing"
 OnRowUpdating="gv_RowUpdating" OnRowCancelingEdit="gv_RowCancelingEdit"><Columns>
<asp:BoundField DataField="PlanId" HeaderText="ID" ReadOnly="true" />
<asp:BoundField DataField="Name" HeaderText="Tên gói" HtmlEncode="true" />
<asp:BoundField DataField="Category" HeaderText="Loại" HtmlEncode="true" />
<asp:BoundField DataField="BillingCycle" HeaderText="Chu kỳ (Monthly/Yearly)" HtmlEncode="true" />
<asp:BoundField DataField="CpuCores" HeaderText="CPU" />
<asp:BoundField DataField="RamGb" HeaderText="RAM" />
<asp:BoundField DataField="SsdGb" HeaderText="SSD" />
<asp:BoundField DataField="GpuCount" HeaderText="GPU" />
<asp:BoundField DataField="PricePerHour" HeaderText="Giá/giờ" />
<asp:BoundField DataField="PricePerMonth" HeaderText="Giá gốc/kỳ" />
<asp:BoundField DataField="SalePercent" HeaderText="Sale (%)" />
<asp:TemplateField HeaderText="Giá sau Sale">
    <ItemTemplate>
        <strong><%# FormatSalePrice(Eval("PricePerMonth"), Eval("SalePercent"), Eval("BillingCycle")) %></strong>
    </ItemTemplate>
</asp:TemplateField>
<asp:BoundField DataField="Description" HeaderText="Mô tả" HtmlEncode="true" />
<asp:CheckBoxField DataField="IsActive" HeaderText="Đang bán" />
<asp:CommandField ShowEditButton="true" EditText="Sửa" UpdateText="Lưu" CancelText="Hủy"
 ButtonType="Button" ControlStyle-CssClass="btn secondary btn-sm" />
<asp:TemplateField><ItemTemplate>
<asp:Button runat="server" Text="Xóa/Ngừng" CssClass="btn danger btn-sm" CommandName="Delete"
 OnClientClick="return confirm('Xác nhận?');" /></ItemTemplate></asp:TemplateField>
</Columns></asp:GridView></div>
</asp:Content>
