<%@ Page Title="Quản lý gói" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Plans.aspx.cs" Inherits="CloudCampus.AdminPlans" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Quản lý gói - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<nav class="subnav" aria-label="Điều hướng quản trị"><a href="Dashboard.aspx">Tổng quan</a><a href="Plans.aspx" class="active">Gói</a><a href="Nodes.aspx">Node</a><a href="Users.aspx">Người dùng</a><a href="Coupons.aspx">Mã giảm giá</a><a href="Reports.aspx">Báo cáo</a></nav>
<div class="page-head"><h2>Quản lý gói dịch vụ</h2><p>Thêm gói tháng/năm với giá gốc trước, sau này bật/điều chỉnh % giảm giá (Sale) bất kỳ lúc nào mà không mất giá gốc.</p></div>
<asp:Label ID="lblMsg" runat="server" Visible="false" />

<div class="grid" style="margin-bottom:16px">
    <div class="card">
        <h3>Thêm gói mới</h3>
        <label>Tên gói</label><asp:TextBox ID="txtName" runat="server" placeholder="VD: VPS Pro L (Năm)" />
        <label>Danh mục</label>
        <asp:DropDownList ID="ddlCategory" runat="server">
            <asp:ListItem>VPS</asp:ListItem>
            <asp:ListItem>GPU</asp:ListItem>
            <asp:ListItem>Storage</asp:ListItem>
            <asp:ListItem>API</asp:ListItem>
        </asp:DropDownList>
        <label>Chu kỳ thanh toán</label>
        <asp:DropDownList ID="ddlBillingCycle" runat="server">
            <asp:ListItem Value="Monthly" Text="Gói tháng (Monthly)" />
            <asp:ListItem Value="Yearly" Text="Gói năm (Yearly)" />
        </asp:DropDownList>
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px">
            <div><label>CpuCores</label><asp:TextBox ID="txtCpuCores" runat="server" Text="0" /></div>
            <div><label>RamGb</label><asp:TextBox ID="txtRamGb" runat="server" Text="0" /></div>
            <div><label>SsdGb</label><asp:TextBox ID="txtSsdGb" runat="server" Text="0" /></div>
            <div><label>GpuCount</label><asp:TextBox ID="txtGpuCount" runat="server" Text="0" /></div>
        </div>
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px">
            <div><label>Giá theo giờ (đ)</label><asp:TextBox ID="txtPricePerHour" runat="server" Text="0" /></div>
            <div><label>Giá gốc / kỳ (đ)</label><asp:TextBox ID="txtPricePerMonth" runat="server" placeholder="VD: 199000" /></div>
        </div>
        <label>Sale ban đầu (%) — để 0 nếu chưa sale</label>
        <asp:TextBox ID="txtSalePercent" runat="server" Text="0" TextMode="Number" />
        <label>Mô tả ngắn</label>
        <asp:TextBox ID="txtDescription" runat="server" placeholder="Phù hợp cho..." />
        <asp:Button ID="btnAdd" runat="server" Text="Thêm gói" CssClass="btn" OnClick="btnAdd_Click" />
    </div>

    <div class="card">
        <h3>Áp Sale (%) nhanh</h3>
        <p class="muted" style="margin-top:0;font-size:13px">Chọn gói (hoặc toàn bộ gói tháng / gói năm) rồi đặt % giảm giá. Giá gốc được giữ nguyên — đặt về <strong>0%</strong> để hủy sale.</p>
        <label>Phạm vi áp dụng</label>
        <asp:DropDownList ID="ddlSaleTarget" runat="server">
            <asp:ListItem Value="ALL_MONTHLY" Text="Tất cả Gói tháng" />
            <asp:ListItem Value="ALL_YEARLY" Text="Tất cả Gói năm" />
            <asp:ListItem Value="ALL" Text="Tất cả mọi gói" />
        </asp:DropDownList>
        <label>Mức giảm giá Sale (%) — 0 đến 90</label>
        <asp:TextBox ID="txtBulkSale" runat="server" Text="0" TextMode="Number" />
        <asp:Button ID="btnApplySale" runat="server" Text="Áp dụng Sale" CssClass="btn secondary" OnClick="btnApplySale_Click" />
    </div>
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
