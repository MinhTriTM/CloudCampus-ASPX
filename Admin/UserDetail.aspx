<%@ Page Title="Chi tiết người dùng" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="UserDetail.aspx.cs" Inherits="CloudCampus.AdminUserDetail" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Chi tiết người dùng - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<nav class="subnav"><a href="Dashboard.aspx">Tổng quan</a><a href="Plans.aspx">Gói</a><a href="Nodes.aspx">Node</a><a href="Users.aspx" class="active">Người dùng</a><a href="Coupons.aspx">Mã giảm giá</a><a href="Reports.aspx">Báo cáo</a><a href="AuditLogs.aspx">Nhật ký</a></nav>
<div class="page-head-row">
    <div class="page-head">
        <h2>Chi tiết người dùng <asp:Label ID="lblCustomerCode" runat="server" /></h2>
    </div>
    <div class="page-actions">
        <a class="btn secondary btn-sm" href="Users.aspx">← Quay lại danh sách</a>
        <asp:Button ID="btnToggle" runat="server" Text="Khóa tài khoản" CssClass="btn danger btn-sm" OnClick="btnToggle_Click" />
    </div>
</div>

<asp:Label ID="lblMsg" runat="server" Visible="false" />

<asp:Panel ID="pnlDetail" runat="server">
    <div class="md-grid" style="grid-template-columns:repeat(2, minmax(0,1fr))">
        <div class="card md-card">
            <div class="md-card-head">
                <span class="md-head-ico md-ico-blue" aria-hidden="true">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>
                </span>
                <h3>Thông tin tài khoản</h3>
            </div>
            <div class="md-kv-list">
                <div class="md-kv"><span class="md-kv-k">Họ tên</span><span class="md-kv-v"><asp:Label ID="lblFullName" runat="server" /></span></div>
                <div class="md-kv"><span class="md-kv-k">Email</span><span class="md-kv-v"><asp:Label ID="lblEmail" runat="server" /></span></div>
                <div class="md-kv"><span class="md-kv-k">Số điện thoại</span><span class="md-kv-v"><asp:Label ID="lblPhone" runat="server" /></span></div>
                <div class="md-kv"><span class="md-kv-k">Vai trò</span><span class="md-kv-v"><asp:Label ID="lblRole" runat="server" /></span></div>
                <div class="md-kv"><span class="md-kv-k">Trạng thái Online</span><span class="md-kv-v"><asp:Label ID="lblPresence" runat="server" /></span></div>
                <div class="md-kv"><span class="md-kv-k">Hoạt động lần cuối</span><span class="md-kv-v"><asp:Label ID="lblLastSeen" runat="server" /></span></div>
                <div class="md-kv"><span class="md-kv-k">Tài khoản</span><span class="md-kv-v"><asp:Label ID="lblAccountStatus" runat="server" /></span></div>
                <div class="md-kv"><span class="md-kv-k">Ngày tạo</span><span class="md-kv-v"><asp:Label ID="lblCreatedAt" runat="server" /></span></div>
            </div>
        </div>

        <div class="card md-card">
            <div class="md-card-head">
                <span class="md-head-ico md-ico-emerald" aria-hidden="true">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="2" y="5" width="20" height="14" rx="2"/><line x1="2" y1="10" x2="22" y2="10"/></svg>
                </span>
                <h3>Ví &amp; Tài chính</h3>
            </div>
            <div class="md-kv-list">
                <div class="md-kv"><span class="md-kv-k">Số dư hiện tại</span><span class="md-kv-v" style="font-size:18px;color:var(--primary)"><asp:Label ID="lblBalance" runat="server" /></span></div>
                <div class="md-kv"><span class="md-kv-k">Tổng đã nạp</span><span class="md-kv-v"><asp:Label ID="lblTotalTopup" runat="server" /></span></div>
                <div class="md-kv"><span class="md-kv-k">Tổng đã chi</span><span class="md-kv-v"><asp:Label ID="lblTotalSpend" runat="server" /></span></div>
                <div class="md-kv"><span class="md-kv-k">Tổng đã hoàn</span><span class="md-kv-v"><asp:Label ID="lblTotalRefund" runat="server" /></span></div>
                <div class="md-kv"><span class="md-kv-k">Tổng số máy đã thuê</span><span class="md-kv-v"><asp:Label ID="lblVmCount" runat="server" /></span></div>
                <div class="md-kv"><span class="md-kv-k">Đăng nhập sai liên tiếp</span><span class="md-kv-v"><asp:Label ID="lblFailedLogins" runat="server" /></span></div>
            </div>
        </div>
    </div>

    <h3>Máy ảo của người dùng</h3>
    <div class="table-wrap">
        <asp:GridView ID="gvMachines" runat="server" CssClass="data" AutoGenerateColumns="false" EmptyDataText="Chưa thuê máy nào.">
            <Columns>
                <asp:TemplateField HeaderText="Mã máy">
                    <ItemTemplate><code class="mono"><%# CloudCampus.EntityCode.MachineCode(Eval("VmId"), Eval("StartAt")) %></code></ItemTemplate>
                </asp:TemplateField>
                <asp:BoundField DataField="PlanName" HeaderText="Gói" HtmlEncode="true" />
                <asp:BoundField DataField="IpAddress" HeaderText="IP" HtmlEncode="true" />
                <asp:BoundField DataField="OsName" HeaderText="HĐH" HtmlEncode="true" />
                <asp:TemplateField HeaderText="Trạng thái">
                    <ItemTemplate><span class="badge <%# Convert.ToString(Eval("Status")).ToLower() %>"><%# HttpUtility.HtmlEncode(Eval("Status")) %></span></ItemTemplate>
                </asp:TemplateField>
                <asp:BoundField DataField="ExpireAt" HeaderText="Hết hạn" DataFormatString="{0:dd/MM/yyyy HH:mm}" />
            </Columns>
        </asp:GridView>
    </div>

    <h3>Giao dịch gần đây</h3>
    <div class="table-wrap">
        <asp:GridView ID="gvTx" runat="server" CssClass="data" AutoGenerateColumns="false" EmptyDataText="Chưa có giao dịch nào.">
            <Columns>
                <asp:TemplateField HeaderText="Mã GD">
                    <ItemTemplate><code class="mono"><%# CloudCampus.EntityCode.TransactionCode(Eval("TransactionId"), Eval("CreatedAt")) %></code></ItemTemplate>
                </asp:TemplateField>
                <asp:BoundField DataField="Type" HeaderText="Loại" HtmlEncode="true" />
                <asp:BoundField DataField="Amount" HeaderText="Số tiền (đ)" DataFormatString="{0:N0}" />
                <asp:BoundField DataField="Note" HeaderText="Ghi chú" HtmlEncode="true" />
                <asp:BoundField DataField="CreatedAt" HeaderText="Ngày" DataFormatString="{0:dd/MM/yyyy HH:mm}" />
            </Columns>
        </asp:GridView>
    </div>
</asp:Panel>
</asp:Content>
