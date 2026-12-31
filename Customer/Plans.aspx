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
        <a class="btn secondary btn-sm" href="Cart.aspx">
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" style="vertical-align:-2px;margin-right:4px">
                <circle cx="9" cy="21" r="1"/><circle cx="20" cy="21" r="1"/><path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"/>
            </svg>
            Giỏ hàng<asp:Label ID="lblCartCount" runat="server" />
        </a>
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

<div class="cycle-tabs" role="tablist" aria-label="Chọn chu kỳ gói">
    <asp:LinkButton ID="btnCycleAll" runat="server" CssClass="cycle-tab active" CommandArgument="" OnClick="btnCycle_Click">Tất cả gói</asp:LinkButton>
    <asp:LinkButton ID="btnCycleMonthly" runat="server" CssClass="cycle-tab" CommandArgument="Monthly" OnClick="btnCycle_Click">Gói tháng</asp:LinkButton>
    <asp:LinkButton ID="btnCycleYearly" runat="server" CssClass="cycle-tab" CommandArgument="Yearly" OnClick="btnCycle_Click">Gói năm</asp:LinkButton>
</div>

<div class="preset-bar" aria-label="Điền nhanh mã khuyến mãi">
    <span class="preset-label">Mã ưu đãi 1 chạm:</span>
    <button type="button" class="preset-chip" onclick="ccApplyCouponAll('SINHVIEN20')">Áp SINHVIEN20 (-20%)</button>
    <button type="button" class="preset-chip" onclick="ccApplyCouponAll('GPU10')">Áp GPU10 (-10%)</button>
</div>

<div class="grid plans-grid">
<asp:Repeater ID="rptPlans" runat="server" OnItemCommand="rptPlans_ItemCommand"><ItemTemplate>
    <div class="card plan-card pl-card pl-cat-<%# CategorySlug(Eval("Category")) %>">
        <div class="pl-head">
            <div class="pl-head-left">
                <span class="pl-cat-badge"><%# CategoryIcon(Eval("Category")) %><%# HttpUtility.HtmlEncode(Eval("Category")) %></span>
                <span class="pl-cycle-chip"><%# CycleLabel(Eval("BillingCycle")) %></span>
                <code class="mono" style="font-size:10.5px;color:var(--outline);padding:2px 6px;border-radius:6px;background:var(--surface-low);border:1px solid var(--outline-variant)"><%# CloudCampus.EntityCode.PlanCode(Eval("PlanId")) %></code>
            </div>
            <div class="plan-top"><%# StatusOrSlotBadge(Container.DataItem) %></div>
        </div>
        <h3 class="pl-title"><%# HttpUtility.HtmlEncode(Eval("Name")) %></h3>
        <p class="pl-desc"><%# HttpUtility.HtmlEncode(Eval("Description")) %></p>

        <div class="pl-price-box">
            <div class="pl-price-stack">
                <%# OriginalPriceHtml(Eval("PricePerMonth"), Eval("SalePercent"), Eval("BillingCycle")) %>
                <div class="pl-price"><%# FormatFinalPrice(Eval("PricePerMonth"), Eval("SalePercent")) %> <span class="pl-cur"><%# PriceUnit(Eval("BillingCycle")) %></span></div>
            </div>
            <div class="pl-price-side">
                <%# SaleBadgeHtml(Eval("SalePercent")) %>
                <asp:PlaceHolder runat="server" Visible='<%# Convert.ToDecimal(Eval("PricePerHour")) > 0 %>'>
                    <span class="pl-hour-chip"><%# string.Format("{0:N0} đ/giờ", Eval("PricePerHour")) %></span>
                </asp:PlaceHolder>
            </div>
        </div>

        <div class="spec-chips pl-specs">
            <asp:PlaceHolder runat="server" Visible='<%# Convert.ToInt32(Eval("CpuCores")) > 0 %>'>
                <span><strong><%# Eval("CpuCores") %></strong> vCPU</span>
            </asp:PlaceHolder>
            <asp:PlaceHolder runat="server" Visible='<%# Convert.ToInt32(Eval("RamGb")) > 0 %>'>
                <span><strong><%# Eval("RamGb") %></strong> GB RAM</span>
            </asp:PlaceHolder>
            <asp:PlaceHolder runat="server" Visible='<%# Convert.ToInt32(Eval("SsdGb")) > 0 %>'>
                <span><strong><%# Eval("SsdGb") %></strong> GB SSD</span>
            </asp:PlaceHolder>
            <asp:PlaceHolder runat="server" Visible='<%# Convert.ToInt32(Eval("GpuCount")) > 0 %>'>
                <span class="pl-spec-gpu"><strong><%# Eval("GpuCount") %></strong> GPU</span>
            </asp:PlaceHolder>
        </div>

        <div class="term-prices pl-terms"><%# TermPrices(Container.DataItem) %></div>

        <div class="plan-actions pl-actions">
            <div class="pl-inputs">
                <div class="pl-months">
                    <asp:TextBox ID="txtMonths" runat="server" Text="1" TextMode="Number" Width="62" />
                    <span><%# QtyUnit(Eval("BillingCycle")) %></span>
                </div>
                <asp:TextBox ID="txtCoupon" runat="server" placeholder="Mã giảm giá" CssClass="pl-coupon" />
            </div>
            <div class="pl-btn-row">
                <asp:Button ID="btnAddCart" runat="server" Text="+ Giỏ hàng" CssClass="btn secondary btn-sm pl-cart-btn" CommandName="AddToCart" CommandArgument='<%# Eval("PlanId") %>' Enabled='<%# CanOrder(Container.DataItem) %>' />
                <asp:Button ID="btnRent" runat="server" Text='<%# OrderButtonText(Container.DataItem) %>' CssClass="btn btn-sm pl-rent-btn" CommandName="Rent" CommandArgument='<%# Eval("PlanId") %>' Enabled='<%# CanOrder(Container.DataItem) %>' />
            </div>
        </div>
    </div>
</ItemTemplate></asp:Repeater>
</div>
<asp:Panel ID="pnlNoPlans" runat="server" Visible="false" CssClass="vm-empty" style="margin-top:16px">
    <h3>Chưa có gói nào trong mục này</h3>
    <p>Hãy chuyển sang tab khác hoặc thêm gói mới trong trang Quản trị gói dịch vụ.</p>
</asp:Panel>
</asp:Content>
