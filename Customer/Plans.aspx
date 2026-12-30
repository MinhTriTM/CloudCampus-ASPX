<%@ Page Title="Gói dịch vụ" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Plans.aspx.cs" Inherits="CloudCampus.CustomerPlans" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Gói dịch vụ - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-head-row">
    <div class="page-head">
        <h2>Thuê gói dịch vụ Cloud</h2>
        <p>VPS làm đồ án, GPU huấn luyện AI theo giờ, lưu trữ NAS bền vững và gói API — trừ trực tiếp vào ví sinh viên.</p>
    </div>
    <div class="page-actions">
        <a class="btn ghost btn-sm" href="/Compare.aspx">So sánh cấu hình</a>
        <a class="btn secondary btn-sm" href="Wallet.aspx">Kiểm tra ví</a>
    </div>
</div>

<asp:Label ID="lblMsg" runat="server" Visible="false" />

<div class="filter-bar">
    <div class="field">
        <label>Tìm kiếm theo tên gói</label>
        <asp:TextBox ID="txtSearch" runat="server" placeholder="Ví dụ: GPU, VPS, NAS..." />
    </div>
    <div class="field">
        <label>Lọc theo danh mục</label>
        <asp:DropDownList ID="ddlCategory" runat="server">
            <asp:ListItem Value="">Tất cả</asp:ListItem>
            <asp:ListItem>VPS</asp:ListItem>
            <asp:ListItem>GPU</asp:ListItem>
            <asp:ListItem>Storage</asp:ListItem>
            <asp:ListItem>API</asp:ListItem>
        </asp:DropDownList>
    </div>
    <asp:Button ID="btnSearch" runat="server" Text="Lọc gói" CssClass="btn secondary" OnClick="btnSearch_Click" />
</div>

<div class="preset-bar" aria-label="Điền nhanh mã khuyến mãi">
    <span class="preset-label">Mã ưu đãi 1 chạm:</span>
    <button type="button" class="preset-chip" onclick="ccApplyCouponAll('SINHVIEN20')">Áp SINHVIEN20 (-20%)</button>
    <button type="button" class="preset-chip" onclick="ccApplyCouponAll('GPU10')">Áp GPU10 (-10%)</button>
</div>

<div class="grid">
<asp:Repeater ID="rptPlans" runat="server" OnItemCommand="rptPlans_ItemCommand"><ItemTemplate>
    <div class="card plan-card">
        <div class="plan-top"><%# SlotBadge(Container.DataItem) %></div>
        <h3><%# HttpUtility.HtmlEncode(Eval("Name")) %></h3>
        <div class="spec-chips">
            <span><%# Eval("CpuCores") %> vCPU</span>
            <span><%# Eval("RamGb") %> GB RAM</span>
            <span><%# Eval("SsdGb") %> GB SSD</span>
            <span><%# Eval("GpuCount") %> GPU</span>
        </div>
        <p><%# HttpUtility.HtmlEncode(Eval("Description")) %></p>
        <p class="price"><%# string.Format("{0:N0} đ", Eval("PricePerMonth")) %> <small>/ tháng</small></p>
        <p class="spec"><%# string.Format("hoặc {0:N0} đ / giờ", Eval("PricePerHour")) %></p>
        <p class="term-prices"><%# TermPrices(Container.DataItem) %></p>
        <div class="plan-actions">
            <asp:TextBox ID="txtMonths" runat="server" Text="1" TextMode="Number" Width="68" /> <span class="muted" style="font-size:13px">tháng</span>
            <asp:TextBox ID="txtCoupon" runat="server" placeholder="Mã giảm giá" Width="125" />
            <asp:Button ID="btnRent" runat="server" Text="Thuê ngay" CssClass="btn" CommandName="Rent" CommandArgument='<%# Eval("PlanId") %>' Enabled='<%# HasSlot(Container.DataItem) %>' />
        </div>
    </div>
</ItemTemplate></asp:Repeater>
</div>
</asp:Content>
