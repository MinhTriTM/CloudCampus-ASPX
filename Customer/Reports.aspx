<%@ Page Title="Báo cáo cá nhân" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Reports.aspx.cs" Inherits="CloudCampus.CustomerReports" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Báo cáo cá nhân - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-head"><h2>Báo cáo cá nhân</h2>
<p>Tổng nạp, chi tiêu, hoàn tiền và máy thuê mới của riêng bạn theo khoảng ngày. Mặc định hiển thị 30 ngày gần nhất, tối đa 366 ngày mỗi lần xem.</p></div>
<asp:Label ID="lblMsg" runat="server" Visible="false" />
<div class="filter-bar">
<div class="field"><label for="txtFrom">Từ ngày</label>
<asp:TextBox ID="txtFrom" runat="server" TextMode="Date" /></div>
<div class="field"><label for="txtTo">Đến ngày</label>
<asp:TextBox ID="txtTo" runat="server" TextMode="Date" /></div>
<asp:Button ID="btnView" runat="server" Text="Xem báo cáo" CssClass="btn" OnClick="btnView_Click" />
<asp:Button ID="btnExportCsv" runat="server" Text="Xuất CSV giao dịch" CssClass="btn secondary" OnClick="btnExportCsv_Click" />
</div>
<p class="muted">File CSV xuất tối đa 5.000 giao dịch trong kỳ đang chọn, có BOM UTF-8 để Excel đọc đúng tiếng Việt và <strong>đã chống CSV injection</strong>: ô chữ bắt đầu bằng <code>=</code>, <code>+</code>, <code>-</code> hoặc <code>@</code> được tiền tố dấu nháy đơn để Excel/Google Sheets hiểu là chữ, không chạy công thức; các ô được quote chuẩn CSV.</p>
<p class="muted"><asp:Label ID="lblPeriod" runat="server" /></p>
<div class="kpi-grid">
<div class="card kpi"><p class="kpi-label">Tổng nạp trong kỳ</p>
<p class="kpi-value"><asp:Label ID="lblTotalDeposit" runat="server" Text="—" /></p>
<p class="kpi-note">Giao dịch loại Deposit.</p></div>
<div class="card kpi"><p class="kpi-label">Tổng chi tiêu trong kỳ</p>
<p class="kpi-value"><asp:Label ID="lblTotalSpend" runat="server" Text="—" /></p>
<p class="kpi-note">Tổng các khoản trừ vào ví.</p></div>
<div class="card kpi"><p class="kpi-label">Tổng hoàn tiền trong kỳ</p>
<p class="kpi-value"><asp:Label ID="lblTotalRefund" runat="server" Text="—" /></p>
<p class="kpi-note">Giao dịch loại Refund.</p></div>
<div class="card kpi"><p class="kpi-label">Số giao dịch trong kỳ</p>
<p class="kpi-value"><asp:Label ID="lblTxCount" runat="server" Text="—" /></p>
<p class="kpi-note">Mọi loại giao dịch của bạn.</p></div>
<div class="card kpi"><p class="kpi-label">Máy thuê mới trong kỳ</p>
<p class="kpi-value"><asp:Label ID="lblNewMachines" runat="server" Text="—" /></p>
<p class="kpi-note">Tính theo ngày bắt đầu thuê.</p></div>
<div class="card kpi"><p class="kpi-label">Số dư ví hiện tại</p>
<p class="kpi-value"><asp:Label ID="lblBalance" runat="server" Text="—" /></p>
<p class="kpi-note">Số dư tại thời điểm xem, không phụ thuộc kỳ lọc.</p></div>
</div>
<h3>Giao dịch trong kỳ</h3>
<p class="muted">Hiển thị tối đa 1.000 giao dịch gần nhất trong kỳ; xuất CSV lấy tối đa 5.000 dòng.</p>
<div class="table-wrap"><asp:GridView ID="gvTransactions" runat="server" CssClass="data" AutoGenerateColumns="false"
 EmptyDataText="Không có giao dịch nào trong kỳ đã chọn."><Columns>
<asp:BoundField DataField="TransactionId" HeaderText="#" />
<asp:BoundField DataField="Type" HeaderText="Loại" HtmlEncode="true" />
<asp:BoundField DataField="Amount" HeaderText="Số tiền" DataFormatString="{0:N0} đ" />
<asp:BoundField DataField="Note" HeaderText="Ghi chú" HtmlEncode="true" />
<asp:BoundField DataField="CreatedAt" HeaderText="Thời gian" DataFormatString="{0:dd/MM/yyyy HH:mm}" />
</Columns></asp:GridView></div>
<h3>Máy thuê mới trong kỳ</h3>
<p class="muted">Hiển thị tối đa 1.000 máy bắt đầu thuê trong kỳ đã chọn.</p>
<div class="table-wrap"><asp:GridView ID="gvMachines" runat="server" CssClass="data" AutoGenerateColumns="false"
 EmptyDataText="Không có máy nào được thuê mới trong kỳ đã chọn."><Columns>
<asp:BoundField DataField="VmId" HeaderText="#" />
<asp:BoundField DataField="PlanName" HeaderText="Gói" HtmlEncode="true" />
<asp:BoundField DataField="OsName" HeaderText="Hệ điều hành" HtmlEncode="true" />
<asp:TemplateField HeaderText="Trạng thái"><ItemTemplate>
<span class="badge <%# StatusBadgeClass(Eval("Status")) %>"><%# HttpUtility.HtmlEncode(Eval("Status")) %></span>
</ItemTemplate></asp:TemplateField>
<asp:BoundField DataField="StartAt" HeaderText="Bắt đầu" DataFormatString="{0:dd/MM/yyyy HH:mm}" NullDisplayText="—" />
<asp:BoundField DataField="ExpireAt" HeaderText="Hết hạn" DataFormatString="{0:dd/MM/yyyy HH:mm}" NullDisplayText="—" />
</Columns></asp:GridView></div>
</asp:Content>
