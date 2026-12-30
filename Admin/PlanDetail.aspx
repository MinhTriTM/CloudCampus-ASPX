<%@ Page Title="Chi tiết gói dịch vụ" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="PlanDetail.aspx.cs" Inherits="CloudCampus.AdminPlanDetail" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Chi tiết gói - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<nav class="subnav" aria-label="Điều hướng quản trị"><a href="Dashboard.aspx">Tổng quan</a><a href="Plans.aspx" class="active">Gói</a><a href="Nodes.aspx">Node</a><a href="Users.aspx">Người dùng</a><a href="Coupons.aspx">Mã giảm giá</a><a href="Reports.aspx">Báo cáo</a></nav>
<div class="page-head-row">
    <div class="page-head">
        <h2>Chi tiết gói #<asp:Label ID="lblPlanId" runat="server" /></h2>
    </div>
    <div class="page-actions">
        <a class="btn secondary btn-sm" href="Plans.aspx">← Quay lại danh sách gói</a>
    </div>
</div>

<asp:Label ID="lblMsg" runat="server" Visible="false" />

<asp:Panel ID="pnlForm" runat="server" CssClass="card" style="max-width:720px">
    <label>Tên gói</label>
    <asp:TextBox ID="txtName" runat="server" />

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
        <div><label>CPU (core)</label><asp:TextBox ID="txtCpuCores" runat="server" TextMode="Number" /></div>
        <div><label>RAM (GB)</label><asp:TextBox ID="txtRamGb" runat="server" TextMode="Number" /></div>
        <div><label>SSD (GB)</label><asp:TextBox ID="txtSsdGb" runat="server" TextMode="Number" /></div>
        <div><label>GPU</label><asp:TextBox ID="txtGpuCount" runat="server" TextMode="Number" /></div>
    </div>

    <div style="display:grid;grid-template-columns:repeat(3, minmax(0,1fr));gap:12px">
        <div><label>Giá theo giờ (đ)</label><asp:TextBox ID="txtPricePerHour" runat="server" /></div>
        <div><label>Giá gốc / kỳ (đ)</label><asp:TextBox ID="txtPricePerMonth" runat="server" /></div>
        <div><label>Mức Sale (%)</label><asp:TextBox ID="txtSalePercent" runat="server" TextMode="Number" /></div>
    </div>

    <div class="pl-price-box" style="margin:6px 0 14px">
        <div class="pl-price-stack">
            <span class="muted" style="font-size:12px;font-weight:600">Giá bán thực tế hiện tại</span>
            <div class="pl-price" style="font-size:22px"><asp:Label ID="lblPreviewPrice" runat="server" /></div>
        </div>
        <asp:Label ID="lblPreviewSale" runat="server" />
    </div>

    <label>Mô tả ngắn</label>
    <asp:TextBox ID="txtDescription" runat="server" />

    <label style="display:inline-flex;align-items:center;gap:8px;margin:8px 0 16px;cursor:pointer">
        <asp:CheckBox ID="chkIsActive" runat="server" />
        <span>Đang mở bán</span>
    </label>

    <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px">
        <div style="display:flex;gap:10px;flex-wrap:wrap">
            <asp:Button ID="btnSave" runat="server" Text="Lưu thay đổi" CssClass="btn" OnClick="btnSave_Click" />
            <a class="btn secondary" href="Plans.aspx">Quay lại</a>
        </div>
        <asp:Button ID="btnDelete" runat="server" Text="Xóa gói" CssClass="btn danger" OnClick="btnDelete_Click"
            OnClientClick="return confirm('Xác nhận xóa gói dịch vụ này?');" />
    </div>
</asp:Panel>
</asp:Content>
