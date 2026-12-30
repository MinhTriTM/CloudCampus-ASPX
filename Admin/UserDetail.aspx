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

    <div class="card" style="margin-bottom:18px;padding:16px 20px">
        <h3 style="margin:0 0 12px;font-size:15.5px">Tổng quan dịch vụ đã sử dụng</h3>
        <div style="display:grid;grid-template-columns:repeat(5, minmax(0,1fr));gap:10px">
            <div style="padding:12px;border-radius:12px;background:var(--surface-low);border:1px solid var(--outline-variant)">
                <div class="muted" style="font-size:12px">Máy đang chạy</div>
                <strong style="font-size:20px;color:#059669"><asp:Label ID="lblRunningVms" runat="server" /></strong>
            </div>
            <div style="padding:12px;border-radius:12px;background:var(--surface-low);border:1px solid var(--outline-variant)">
                <div class="muted" style="font-size:12px">Hóa đơn đã tạo</div>
                <strong style="font-size:20px"><asp:Label ID="lblInvoiceCount" runat="server" /></strong>
            </div>
            <div style="padding:12px;border-radius:12px;background:var(--surface-low);border:1px solid var(--outline-variant)">
                <div class="muted" style="font-size:12px">Snapshot</div>
                <strong style="font-size:20px"><asp:Label ID="lblSnapshotCount" runat="server" /></strong>
            </div>
            <div style="padding:12px;border-radius:12px;background:var(--surface-low);border:1px solid var(--outline-variant)">
                <div class="muted" style="font-size:12px">Quy tắc Firewall</div>
                <strong style="font-size:20px"><asp:Label ID="lblFirewallCount" runat="server" /></strong>
            </div>
            <div style="padding:12px;border-radius:12px;background:var(--surface-low);border:1px solid var(--outline-variant)">
                <div class="muted" style="font-size:12px">API Key / Ticket</div>
                <strong style="font-size:20px"><asp:Label ID="lblApiTicketCount" runat="server" /></strong>
            </div>
        </div>
    </div>

    <h3>Máy ảo đã thuê &amp; sử dụng gần nhất</h3>
    <div class="table-wrap">
        <asp:GridView ID="gvMachines" runat="server" CssClass="data" AutoGenerateColumns="false" EmptyDataText="Chưa thuê máy nào.">
            <Columns>
                <asp:TemplateField HeaderText="Mã máy">
                    <ItemTemplate><code class="mono"><%# CloudCampus.EntityCode.MachineCode(Eval("VmId"), Eval("StartAt")) %></code></ItemTemplate>
                </asp:TemplateField>
                <asp:BoundField DataField="PlanName" HeaderText="Gói" HtmlEncode="true" />
                <asp:BoundField DataField="Category" HeaderText="Loại" HtmlEncode="true" />
                <asp:TemplateField HeaderText="Cấu hình">
                    <ItemTemplate><%# FormatSpec(Eval("CpuCores"), Eval("RamGb"), Eval("SsdGb"), Eval("GpuCount")) %></ItemTemplate>
                </asp:TemplateField>
                <asp:BoundField DataField="NodeName" HeaderText="Node" HtmlEncode="true" />
                <asp:BoundField DataField="IpAddress" HeaderText="IP" HtmlEncode="true" />
                <asp:TemplateField HeaderText="Trạng thái">
                    <ItemTemplate><span class="badge <%# Convert.ToString(Eval("Status")).ToLower() %>"><%# HttpUtility.HtmlEncode(Eval("Status")) %></span></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="CPU / RAM gần nhất">
                    <ItemTemplate><%# FormatUsage(Eval("CpuPercent"), Eval("RamPercent"), Eval("BandwidthMb")) %></ItemTemplate>
                </asp:TemplateField>
                <asp:BoundField DataField="StartAt" HeaderText="Ngày thuê" DataFormatString="{0:dd/MM/yyyy}" />
                <asp:BoundField DataField="ExpireAt" HeaderText="Hết hạn" DataFormatString="{0:dd/MM/yyyy}" />
            </Columns>
        </asp:GridView>
    </div>

    <h3>Hóa đơn đã thuê / gia hạn</h3>
    <div class="table-wrap">
        <asp:GridView ID="gvInvoices" runat="server" CssClass="data" AutoGenerateColumns="false" EmptyDataText="Chưa có hóa đơn nào.">
            <Columns>
                <asp:TemplateField HeaderText="Mã đơn hàng">
                    <ItemTemplate><code class="mono"><%# CloudCampus.EntityCode.OrderCode(Eval("InvoiceId"), Eval("CreatedAt")) %></code></ItemTemplate>
                </asp:TemplateField>
                <asp:BoundField DataField="PlanName" HeaderText="Gói" HtmlEncode="true" />
                <asp:BoundField DataField="Amount" HeaderText="Số tiền (đ)" DataFormatString="{0:N0}" />
                <asp:BoundField DataField="DiscountPercent" HeaderText="Giảm (%)" />
                <asp:TemplateField HeaderText="Kỳ hạn">
                    <ItemTemplate><%# FormatPeriod(Eval("PeriodStart"), Eval("PeriodEnd")) %></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Trạng thái">
                    <ItemTemplate><span class="badge <%# Convert.ToString(Eval("Status")).ToLower() %>"><%# HttpUtility.HtmlEncode(Eval("Status")) %></span></ItemTemplate>
                </asp:TemplateField>
                <asp:BoundField DataField="CreatedAt" HeaderText="Ngày tạo" DataFormatString="{0:dd/MM/yyyy HH:mm}" />
            </Columns>
        </asp:GridView>
    </div>

    <h3>Giao dịch ví gần đây</h3>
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
