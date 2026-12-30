<%@ Page Title="Hồ sơ" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Profile.aspx.cs" Inherits="CloudCampus.CustomerProfile" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Hồ sơ - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-head">
    <h2>Hồ sơ cá nhân</h2>
</div>

<asp:Label ID="lblMsg" runat="server" Visible="false" />

<div class="pf-layout">
    <!-- Cột trái: Avatar lớn + thông tin tóm tắt -->
    <aside class="pf-aside">
        <div class="pf-avatar-wrap">
            <div class="pf-avatar" aria-hidden="true">
                <asp:Label ID="lblInitials" runat="server" Text="SV" />
            </div>
        </div>

        <div class="pf-identity">
            <h3 class="pf-name"><asp:Label ID="lblDisplayName" runat="server" /></h3>
            <div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap">
                <span class="pf-role-pill"><asp:Label ID="lblRole" runat="server" /></span>
                <code class="mono" title="Mã khách hàng"><asp:Label ID="lblCustomerCode" runat="server" /></code>
            </div>
        </div>

        <div class="pf-meta">
            <div class="pf-meta-row">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="2" y="4" width="20" height="16" rx="2"/><path d="m22 7-8.97 5.7a1.94 1.94 0 0 1-2.06 0L2 7"/></svg>
                <span><asp:Label ID="lblEmail" runat="server" /></span>
            </div>
            <div class="pf-meta-row">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6 19.79 19.79 0 0 1-3.07-8.67A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72c.127.96.361 1.903.7 2.81a2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.27-1.27a2 2 0 0 1 2.11-.45c.907.339 1.85.573 2.81.7A2 2 0 0 1 22 16.92z"/></svg>
                <span><asp:Label ID="lblPhoneView" runat="server" Text="Chưa cập nhật" /></span>
            </div>
            <div class="pf-meta-row">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg>
                <span>Tham gia: <asp:Label ID="lblCreatedAt" runat="server" /></span>
            </div>
        </div>

        <asp:Button ID="btnEditToggle" runat="server" Text="Chỉnh sửa hồ sơ" CssClass="btn secondary btn-sm" OnClick="btnEditToggle_Click" CausesValidation="false" Style="width:100%" />

        <asp:Panel ID="pnlEdit" runat="server" Visible="false" CssClass="card pf-edit-panel">
            <label>Họ và tên</label>
            <asp:TextBox ID="txtFullName" runat="server" MaxLength="100" />
            <label style="margin-top:8px">Số điện thoại</label>
            <asp:TextBox ID="txtPhone" runat="server" MaxLength="20" TextMode="Phone" placeholder="0901234567" />
            <div style="display:flex;gap:8px;margin-top:12px">
                <asp:Button ID="btnCancelEdit" runat="server" Text="Hủy" CssClass="btn ghost btn-sm" OnClick="btnCancelEdit_Click" CausesValidation="false" Style="flex:1" />
                <asp:Button ID="btnSave" runat="server" Text="Lưu" CssClass="btn btn-sm" OnClick="btnSave_Click" Style="flex:1" />
            </div>
        </asp:Panel>
    </aside>

    <!-- Cột phải: Thống kê gọn + 4 biểu đồ trực quan -->
    <section class="pf-main">
        <div class="pf-stats">
            <div class="pf-stat-card">
                <span class="pf-stat-label">Máy ảo đang dùng</span>
                <strong class="pf-stat-val"><asp:Label ID="lblVmCount" runat="server" Text="0" /></strong>
            </div>
            <div class="pf-stat-card">
                <span class="pf-stat-label">Số dư ví</span>
                <strong class="pf-stat-val"><asp:Label ID="lblBalance" runat="server" Text="0 đ" /></strong>
            </div>
            <div class="pf-stat-card">
                <span class="pf-stat-label">Hóa đơn</span>
                <strong class="pf-stat-val"><asp:Label ID="lblInvoiceCount" runat="server" Text="0" /></strong>
            </div>
        </div>

        <!-- 1. Chi tiêu theo tháng / theo năm -->
        <div class="card pf-chart-card">
            <div class="pf-chart-head">
                <h3><asp:Label ID="lblSpendChartTitle" runat="server" Text="Chi tiêu theo tháng (6 tháng gần nhất)" /></h3>
                <div style="display:flex;align-items:center;gap:12px;flex-wrap:wrap">
                    <div class="pf-legend">
                        <span><i class="lg-dep"></i>Nạp ví</span>
                        <span><i class="lg-spend"></i>Chi thuê &amp; gia hạn</span>
                        <span><i class="lg-ref"></i>Hoàn tiền</span>
                    </div>
                    <asp:DropDownList ID="ddlSpendRange" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlSpendRange_SelectedIndexChanged" CssClass="pf-range-select">
                        <asp:ListItem Value="month" Selected="True">Theo tháng</asp:ListItem>
                        <asp:ListItem Value="year">Theo năm</asp:ListItem>
                    </asp:DropDownList>
                </div>
            </div>
            <asp:Literal ID="litMonthlyChart" runat="server" />
        </div>

        <!-- 2 & 3. Cơ cấu dịch vụ (Donut) + Tài nguyên máy ảo -->
        <div class="pf-charts-2col">
            <div class="card pf-chart-card">
                <h3>Cơ cấu dịch vụ đã thuê</h3>
                <asp:Literal ID="litDonutChart" runat="server" />
            </div>
            <div class="card pf-chart-card">
                <h3>Tài nguyên máy ảo đang dùng</h3>
                <asp:Literal ID="litResourceBars" runat="server" />
            </div>
        </div>

        <!-- 4. Lịch sử hoạt động (Heatmap 12 tuần) -->
        <div class="card pf-chart-card">
            <div class="pf-chart-head">
                <h3>Lịch sử hoạt động (12 tuần)</h3>
                <div class="pf-hm-scale" aria-hidden="true">
                    <span>Ít</span>
                    <i class="lv0"></i><i class="lv1"></i><i class="lv2"></i><i class="lv3"></i><i class="lv4"></i>
                    <span>Nhiều</span>
                </div>
            </div>
            <asp:Literal ID="litHeatmap" runat="server" />
        </div>
    </section>
</div>
</asp:Content>
