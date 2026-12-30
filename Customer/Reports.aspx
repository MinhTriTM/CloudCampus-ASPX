<%@ Page Title="Báo cáo cá nhân" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Reports.aspx.cs" Inherits="CloudCampus.CustomerReports" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Báo cáo cá nhân - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-head-row">
    <div class="page-head">
        <h2>Báo cáo chi tiêu cá nhân</h2>
        <p>Thống kê tổng nạp, chi tiêu, hoàn tiền và máy thuê mới theo khoảng ngày (mặc định 30 ngày gần nhất, tối đa 366 ngày).</p>
    </div>
    <div class="page-actions">
        <a class="btn ghost btn-sm" href="Wallet.aspx">Ví sinh viên</a>
        <a class="btn secondary btn-sm" href="Invoices.aspx">Hóa đơn</a>
    </div>
</div>

<asp:Label ID="lblMsg" runat="server" Visible="false" />

<div class="filter-bar">
    <div class="field"><label for="txtFrom">Từ ngày</label><asp:TextBox ID="txtFrom" runat="server" TextMode="Date" /></div>
    <div class="field"><label for="txtTo">Đến ngày</label><asp:TextBox ID="txtTo" runat="server" TextMode="Date" /></div>
    <asp:Button ID="btnView" runat="server" Text="Xem báo cáo" CssClass="btn" OnClick="btnView_Click" />
    <asp:Button ID="btnExportCsv" runat="server" Text="Xuất CSV giao dịch" CssClass="btn secondary" OnClick="btnExportCsv_Click" />
</div>

<p class="muted" style="margin-bottom:6px">CSV xuất tối đa 5.000 dòng kèm BOM UTF-8 và <strong>chống CSV injection</strong> an toàn cho Excel/Google Sheets.</p>
<p class="muted" style="margin-bottom:20px"><asp:Label ID="lblPeriod" runat="server" /></p>

<div class="kpi-grid">
    <div class="kpi kpi-teal"><p class="kpi-label">Tổng nạp trong kỳ</p><p class="kpi-value"><asp:Label ID="lblTotalDeposit" runat="server" Text="—" /></p><p class="kpi-note">Giao dịch nạp ví (Deposit)</p></div>
    <div class="kpi kpi-indigo"><p class="kpi-label">Tổng chi tiêu</p><p class="kpi-value"><asp:Label ID="lblTotalSpend" runat="server" Text="—" /></p><p class="kpi-note">Các khoản thuê &amp; gia hạn</p></div>
    <div class="kpi kpi-amber"><p class="kpi-label">Tổng hoàn tiền</p><p class="kpi-value"><asp:Label ID="lblTotalRefund" runat="server" Text="—" /></p><p class="kpi-note">Giao dịch hoàn phần chưa dùng</p></div>
    <div class="kpi"><p class="kpi-label">Số giao dịch</p><p class="kpi-value"><asp:Label ID="lblTxCount" runat="server" Text="—" /></p><p class="kpi-note">Tổng lượt phát sinh trong kỳ</p></div>
    <div class="kpi kpi-teal"><p class="kpi-label">Máy thuê mới</p><p class="kpi-value"><asp:Label ID="lblNewMachines" runat="server" Text="—" /></p><p class="kpi-note">Tính theo ngày khởi tạo</p></div>
    <div class="kpi kpi-indigo"><p class="kpi-label">Số dư ví hiện tại</p><p class="kpi-value"><asp:Label ID="lblBalance" runat="server" Text="—" /></p><p class="kpi-note">Tại thời điểm truy vấn</p></div>
</div>

<h3>Giao dịch trong kỳ</h3>
<div class="table-wrap">
    <asp:GridView ID="gvTransactions" runat="server" CssClass="data" AutoGenerateColumns="false" EmptyDataText="Không có giao dịch nào trong kỳ đã chọn.">
        <Columns>
            <asp:BoundField DataField="TransactionId" HeaderText="#" />
            <asp:BoundField DataField="Type" HeaderText="Loại" HtmlEncode="true" />
            <asp:BoundField DataField="Amount" HeaderText="Số tiền" DataFormatString="{0:N0} đ" />
            <asp:BoundField DataField="Note" HeaderText="Ghi chú" HtmlEncode="true" />
            <asp:BoundField DataField="CreatedAt" HeaderText="Thời gian" DataFormatString="{0:dd/MM/yyyy HH:mm}" />
        </Columns>
    </asp:GridView>
</div>

<h3>Máy thuê mới trong kỳ</h3>
<div class="table-wrap">
    <asp:GridView ID="gvMachines" runat="server" CssClass="data" AutoGenerateColumns="false" EmptyDataText="Không có máy nào được thuê mới trong kỳ đã chọn.">
        <Columns>
            <asp:BoundField DataField="VmId" HeaderText="#" />
            <asp:BoundField DataField="PlanName" HeaderText="Gói" HtmlEncode="true" />
            <asp:BoundField DataField="OsName" HeaderText="Hệ điều hành" HtmlEncode="true" />
            <asp:TemplateField HeaderText="Trạng thái"><ItemTemplate>
                <span class="badge <%# StatusBadgeClass(Eval("Status")) %>"><%# HttpUtility.HtmlEncode(Eval("Status")) %></span>
            </ItemTemplate></asp:TemplateField>
            <asp:BoundField DataField="StartAt" HeaderText="Bắt đầu" DataFormatString="{0:dd/MM/yyyy HH:mm}" NullDisplayText="—" />
            <asp:BoundField DataField="ExpireAt" HeaderText="Hết hạn" DataFormatString="{0:dd/MM/yyyy HH:mm}" NullDisplayText="—" />
        </Columns>
    </asp:GridView>
</div>
</asp:Content>
