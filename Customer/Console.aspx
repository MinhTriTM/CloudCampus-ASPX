<%@ Page Title="Console máy" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Console.aspx.cs" Inherits="CloudCampus.MachineConsole" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Console máy - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<p><a href="MyMachines.aspx">← Máy của tôi</a> ·
<asp:HyperLink ID="hlDetail" runat="server" Text="Chi tiết máy" /></p>
<div class="page-head"><h2>Console máy <asp:Label ID="lblVmId" runat="server" /></h2>
<p>Xem thông tin máy, nhật ký sử dụng gần nhất và bật/tắt/gia hạn ngay tại đây.</p></div>
<asp:Label ID="lblMsg" runat="server" Visible="false" />
<asp:Panel ID="pnlDetail" runat="server">
<div class="grid">
<div class="card"><h3>Máy ảo</h3>
<p>Trạng thái: <asp:Label ID="lblStatus" runat="server" /><br />
Hệ điều hành: <asp:Label ID="lblOs" runat="server" /><br />
IP nội bộ: <asp:Label ID="lblIp" runat="server" /><br />
Node: <asp:Label ID="lblNode" runat="server" /><br />
Ngày tạo: <asp:Label ID="lblStartAt" runat="server" /><br />
Hết hạn: <asp:Label ID="lblExpireAt" runat="server" />
(<asp:Label ID="lblDaysLeft" runat="server" />)</p></div>
<div class="card"><h3>Gói dịch vụ</h3>
<p class="price"><asp:Label ID="lblPlanName" runat="server" /></p>
<p>Loại: <asp:Label ID="lblCategory" runat="server" /><br />
CPU: <asp:Label ID="lblCpu" runat="server" /> core · RAM: <asp:Label ID="lblRam" runat="server" /> GB<br />
SSD: <asp:Label ID="lblSsd" runat="server" /> GB · GPU: <asp:Label ID="lblGpu" runat="server" /><br />
Giá: <asp:Label ID="lblPriceMonth" runat="server" /> đ/tháng ·
<asp:Label ID="lblPriceHour" runat="server" /> đ/giờ</p></div>
</div>
<div class="card"><h3>Console (mô phỏng)</h3>
<p class="muted">Đây là khối console <strong>mô phỏng</strong> để minh họa giao diện:
trang này <strong>không kết nối SSH/RDP thật</strong> tới máy, không chạy lệnh nào
trên máy của bạn và không nhận mật khẩu/khóa đăng nhập.</p>
<div class="console-box">
<asp:Literal ID="litConsole" runat="server" />
</div>
<h3>Lệnh mẫu an toàn (chỉ để tham khảo)</h3>
<p class="muted">Các lệnh dưới đây chỉ hiển thị dạng văn bản theo hệ điều hành của máy,
trang không thực thi chúng. Khi có kết nối thật, đây là các lệnh chỉ-đọc an toàn để
kiểm tra nhanh tình trạng máy.</p>
<div class="console-commands">
<asp:Literal ID="litCommands" runat="server" />
</div></div>
<div class="warn-box"><strong>⚠ Lưu ý vận hành:</strong>
Máy được <strong>tự động gia hạn trừ vào ví</strong> khi tới hạn cho tới khi bạn hủy/xóa máy;
hãy giữ đủ số dư hoặc hủy máy nếu không còn dùng.
<strong>Hủy/xóa máy là mất dữ liệu vĩnh viễn</strong> — hãy sao lưu dữ liệu quan trọng
trước khi hủy, thao tác này không khôi phục được.</div>
<div class="card"><h3>Thao tác</h3>
<asp:Button ID="btnStart" runat="server" Text="Bật máy" CssClass="btn secondary" OnClick="btnStart_Click" />
<asp:Button ID="btnStop" runat="server" Text="Tắt máy" CssClass="btn secondary" OnClick="btnStop_Click" />
<label for="ddlMonths">Gia hạn</label>
<asp:DropDownList ID="ddlMonths" runat="server" style="width:auto">
<asp:ListItem Value="1" Text="1 tháng" />
<asp:ListItem Value="3" Text="3 tháng" />
<asp:ListItem Value="6" Text="6 tháng" />
<asp:ListItem Value="12" Text="12 tháng" />
</asp:DropDownList>
<asp:Button ID="btnRenew" runat="server" Text="Gia hạn (trừ ví)" CssClass="btn" OnClick="btnRenew_Click" />
<p>Gia hạn trừ tiền từ ví nội bộ; không đủ số dư máy sẽ bị tạm dừng (Suspended).
Máy đã hủy (Cancelled) không thể bật/tắt/gia hạn lại.</p></div>
<h3>Nhật ký sử dụng gần nhất (tối đa 20 dòng)</h3>
<div class="table-wrap"><asp:GridView ID="gvUsage" runat="server" CssClass="data" AutoGenerateColumns="false"
 EmptyDataText="Chưa có nhật ký sử dụng cho máy này."><Columns>
<asp:BoundField DataField="UsageId" HeaderText="#" />
<asp:BoundField DataField="CpuPercent" HeaderText="CPU (%)" DataFormatString="{0}%" />
<asp:BoundField DataField="RamPercent" HeaderText="RAM (%)" DataFormatString="{0}%" />
<asp:BoundField DataField="BandwidthMb" HeaderText="Băng thông (MB)" DataFormatString="{0:N0}" />
<asp:BoundField DataField="RecordedAt" HeaderText="Ghi nhận lúc" DataFormatString="{0:dd/MM/yyyy HH:mm}" />
</Columns></asp:GridView></div>
</asp:Panel>
</asp:Content>
