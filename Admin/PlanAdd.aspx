<%@ Page Title="Thêm gói mới" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="PlanAdd.aspx.cs" Inherits="CloudCampus.AdminPlanAdd" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Thêm gói mới - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<nav class="subnav" aria-label="Điều hướng quản trị"><a href="Dashboard.aspx">Tổng quan</a><a href="Plans.aspx" class="active">Gói</a><a href="Nodes.aspx">Node</a><a href="Users.aspx">Người dùng</a><a href="Coupons.aspx">Mã giảm giá</a><a href="Reports.aspx">Báo cáo</a></nav>
<div class="page-head-row">
    <div class="page-head">
        <h2>Thêm gói dịch vụ mới</h2>
    </div>
    <div class="page-actions">
        <a class="btn secondary btn-sm" href="Plans.aspx">← Quay lại danh sách gói</a>
    </div>
</div>

<asp:Label ID="lblMsg" runat="server" Visible="false" />

<div class="card" style="max-width:680px">
    <label>Tên gói</label>
    <asp:TextBox ID="txtName" runat="server" placeholder="VD: VPS Pro L (Năm)" />

    <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px">
        <div>
            <label>Danh mục</label>
            <asp:DropDownList ID="ddlCategory" runat="server">
                <asp:ListItem>VPS</asp:ListItem>
                <asp:ListItem>GPU</asp:ListItem>
                <asp:ListItem>Storage</asp:ListItem>
                <asp:ListItem>API</asp:ListItem>
            </asp:DropDownList>
        </div>
        <div>
            <label>Chu kỳ thanh toán</label>
            <asp:DropDownList ID="ddlBillingCycle" runat="server">
                <asp:ListItem Value="Monthly" Text="Gói tháng (Monthly)" />
                <asp:ListItem Value="Yearly" Text="Gói năm (Yearly)" />
            </asp:DropDownList>
        </div>
    </div>

    <div style="display:grid;grid-template-columns:repeat(4, minmax(0,1fr));gap:12px">
        <div><label>CpuCores</label><asp:TextBox ID="txtCpuCores" runat="server" Text="0" TextMode="Number" /></div>
        <div><label>RamGb</label><asp:TextBox ID="txtRamGb" runat="server" Text="0" TextMode="Number" /></div>
        <div><label>SsdGb</label><asp:TextBox ID="txtSsdGb" runat="server" Text="0" TextMode="Number" /></div>
        <div><label>GpuCount</label><asp:TextBox ID="txtGpuCount" runat="server" Text="0" TextMode="Number" /></div>
    </div>

    <div style="display:grid;grid-template-columns:repeat(3, minmax(0,1fr));gap:12px">
        <div><label>Giá theo giờ (đ)</label><asp:TextBox ID="txtPricePerHour" runat="server" Text="0" /></div>
        <div><label>Giá gốc / kỳ (đ)</label><asp:TextBox ID="txtPricePerMonth" runat="server" placeholder="VD: 199000" /></div>
        <div><label>Sale ban đầu (%)</label><asp:TextBox ID="txtSalePercent" runat="server" Text="0" TextMode="Number" /></div>
    </div>

    <label>Trạng thái gói</label>
    <asp:DropDownList ID="ddlPlanStatus" runat="server">
        <asp:ListItem Value="Active" Text="Đang bán" />
        <asp:ListItem Value="Scheduled" Text="Sắp bán (đã lên lịch)" />
        <asp:ListItem Value="OutOfStock" Text="Hết hàng (chờ bổ sung)" />
        <asp:ListItem Value="Discontinued" Text="Ngừng bán" />
    </asp:DropDownList>

    <label>Mô tả ngắn</label>
    <asp:TextBox ID="txtDescription" runat="server" placeholder="Phù hợp cho làm đồ án, train AI..." />

    <div style="display:flex;gap:10px;margin-top:8px;flex-wrap:wrap">
        <asp:Button ID="btnAdd" runat="server" Text="Thêm gói" CssClass="btn" OnClick="btnAdd_Click" />
        <a class="btn secondary" href="Plans.aspx">Hủy</a>
    </div>
</div>
</asp:Content>
