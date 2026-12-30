<%@ Page Title="Chi tiết máy" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="MachineDetail.aspx.cs" Inherits="CloudCampus.MachineDetail" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Chi tiết máy - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-head">
<p style="margin-bottom:8px"><a class="btn ghost btn-sm" href="MyMachines.aspx">← Quay lại Máy của tôi</a></p>
<h2>Chi tiết máy ảo #<asp:Label ID="lblVmId" runat="server" /></h2>
<p>Theo dõi thông số phần cứng, trạng thái sử dụng tài nguyên, gia hạn và lịch sử hóa đơn của máy.</p>
</div>
<asp:Label ID="lblMsg" runat="server" Visible="false" />
<asp:Panel ID="pnlDetail" runat="server">
<div class="grid">
<div class="card"><h3>Gói dịch vụ</h3>
<p class="price"><asp:Label ID="lblPlanName" runat="server" /></p>
<p>Loại: <asp:Label ID="lblCategory" runat="server" /><br />
CPU: <asp:Label ID="lblCpu" runat="server" /> core · RAM: <asp:Label ID="lblRam" runat="server" /> GB<br />
SSD: <asp:Label ID="lblSsd" runat="server" /> GB · GPU: <asp:Label ID="lblGpu" runat="server" /><br />
Giá: <asp:Label ID="lblPriceMonth" runat="server" /> đ/tháng ·
<asp:Label ID="lblPriceHour" runat="server" /> đ/giờ</p></div>
<div class="card"><h3>Máy ảo</h3>
<p>Trạng thái: <asp:Label ID="lblStatus" runat="server" /><br />
Hệ điều hành: <asp:Label ID="lblOs" runat="server" /><br />
IP nội bộ: <asp:Label ID="lblIp" runat="server" /><br />
Node: <asp:Label ID="lblNode" runat="server" /><br />
Ngày tạo: <asp:Label ID="lblStartAt" runat="server" /><br />
Hết hạn: <asp:Label ID="lblExpireAt" runat="server" />
(<asp:Label ID="lblDaysLeft" runat="server" />)</p></div>
<div class="card"><h3>Sử dụng gần nhất</h3>
<p>CPU: <asp:Label ID="lblUsageCpu" runat="server" /><br />
RAM: <asp:Label ID="lblUsageRam" runat="server" /><br />
Băng thông: <asp:Label ID="lblBandwidth" runat="server" /><br />
Ghi nhận: <asp:Label ID="lblUsageAt" runat="server" /></p></div>
</div>
<div class="warn-box"><strong>⚠ Lưu ý vận hành:</strong>
Máy được <strong>tự động gia hạn trừ vào ví</strong> khi tới hạn cho tới khi bạn hủy/xóa máy;
hãy giữ đủ số dư hoặc hủy máy nếu không còn dùng.
<strong>Hủy/xóa máy là mất dữ liệu vĩnh viễn</strong> — hãy sao lưu dữ liệu quan trọng
trước khi hủy, thao tác này không khôi phục được.</div>
<div class="card"><h3>Thao tác</h3>
<asp:Button ID="btnStart" runat="server" Text="Bật máy" CssClass="btn secondary" OnClick="btnStart_Click" />
<asp:Button ID="btnStop" runat="server" Text="Tắt máy" CssClass="btn secondary" OnClick="btnStop_Click" />
<label for="ddlMonths">Gia hạn</label>
<asp:DropDownList ID="ddlMonths" runat="server">
<asp:ListItem Value="1" Text="1 tháng" />
<asp:ListItem Value="3" Text="3 tháng" />
<asp:ListItem Value="6" Text="6 tháng" />
<asp:ListItem Value="12" Text="12 tháng" />
</asp:DropDownList>
<asp:Button ID="btnRenew" runat="server" Text="Gia hạn (trừ ví)" CssClass="btn" OnClick="btnRenew_Click" />
<asp:Button ID="btnCancel" runat="server" Text="Hủy máy + hoàn tiền phần chưa dùng" CssClass="btn danger"
 OnClick="btnCancel_Click" OnClientClick="return confirm('Hủy máy sẽ XÓA VĨNH VIỄN dữ liệu trên máy và hoàn tiền phần chưa dùng. Tiếp tục?');" />
<p>Gia hạn trừ tiền từ ví nội bộ; không đủ số dư máy sẽ bị tạm dừng (Suspended).
Máy đã hủy không thể bật/gia hạn lại.</p></div>
<h3>Hóa đơn của máy này</h3>
<div class="table-wrap"><asp:GridView ID="gvInvoices" runat="server" CssClass="data" AutoGenerateColumns="false"
 EmptyDataText="Chưa có hóa đơn."><Columns>
<asp:BoundField DataField="InvoiceId" HeaderText="#" />
<asp:BoundField DataField="Amount" HeaderText="Số tiền (đ)" DataFormatString="{0:N0}" />
<asp:BoundField DataField="DiscountPercent" HeaderText="Giảm (%)" />
<asp:BoundField DataField="Status" HeaderText="Trạng thái" HtmlEncode="true" />
<asp:BoundField DataField="CreatedAt" HeaderText="Ngày" DataFormatString="{0:dd/MM/yyyy HH:mm}" />
</Columns></asp:GridView></div>
</asp:Panel>
</asp:Content>
