<%@ Page Title="Tường lửa" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Firewall.aspx.cs" Inherits="CloudCampus.CustomerFirewall" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Tường lửa - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-head"><h2>Tường lửa máy ảo</h2>
<p>Quản lý quy tắc cho phép/chặn kết nối tới máy theo cổng, giao thức và IP nguồn
(bản demo là <strong>mô phỏng</strong>: quy tắc chỉ được ghi vào cơ sở dữ liệu,
<strong>chưa áp lên firewall thật</strong> của máy). Mỗi máy tối đa 50 quy tắc.</p></div>
<asp:Label ID="lblMsg" runat="server" Visible="false" />

<asp:Panel ID="pnlPick" runat="server" Visible="false" CssClass="card form-card">
<label>Chọn máy của bạn</label>
<asp:DropDownList ID="ddlVm" runat="server" />
<asp:Button ID="btnOpen" runat="server" Text="Xem tường lửa" CssClass="btn" OnClick="btnOpen_Click" />
<p class="muted">Chưa có máy nào? <a href="Plans.aspx">Thuê gói đầu tiên</a> bằng số dư ví.</p>
</asp:Panel>

<asp:Panel ID="pnlDetail" runat="server" Visible="false">
<p><a href="MyMachines.aspx">← Máy của tôi</a> ·
<asp:HyperLink ID="hlDetail" runat="server" Text="Chi tiết máy" /> ·
<asp:HyperLink ID="hlConsole" runat="server" Text="Console" /> ·
<asp:HyperLink ID="hlSnapshots" runat="server" Text="Snapshot" /></p>
<div class="card"><h3>Máy <asp:Label ID="lblVmId" runat="server" /> —
<asp:Label ID="lblPlanName" runat="server" /></h3>
<p>Trạng thái: <asp:Label ID="lblStatus" runat="server" /> ·
Hệ điều hành: <asp:Label ID="lblOs" runat="server" /> ·
Hết hạn: <asp:Label ID="lblExpireAt" runat="server" /></p></div>

<div class="card form-card">
<h3><asp:Label ID="lblFormTitle" runat="server" Text="Thêm quy tắc mới" /></h3>
<div class="warn-box"><strong>⚠ Cảnh báo bảo mật:</strong>
không mở cổng quản trị <strong>22 (SSH)</strong> hoặc <strong>3389 (RDP)</strong>
cho <strong>0.0.0.0/0</strong> (mọi IP trên Internet) — bot sẽ quét và tấn công
đăng nhập liên tục. Với cổng quản trị, hãy chỉ cho phép IP của chính bạn,
ví dụ <strong>203.0.113.10/32</strong>.</div>
<asp:Label ID="lblFormNote" runat="server" Visible="false" CssClass="msg-info"
 Text="Máy đã hủy (Cancelled): không thêm/sửa được quy tắc, nhưng vẫn xóa được quy tắc cũ." />
<label>Cổng (1–65535)</label>
<asp:TextBox ID="txtPort" runat="server" MaxLength="5" placeholder="Ví dụ: 443" />
<label>Giao thức</label>
<asp:DropDownList ID="ddlProtocol" runat="server">
<asp:ListItem Value="TCP" Text="TCP" />
<asp:ListItem Value="UDP" Text="UDP" />
</asp:DropDownList>
<label>Hành động</label>
<asp:DropDownList ID="ddlAction" runat="server">
<asp:ListItem Value="Allow" Text="Cho phép" />
<asp:ListItem Value="Deny" Text="Chặn" />
</asp:DropDownList>
<label>IP nguồn (IPv4 hoặc IPv4/CIDR)</label>
<asp:TextBox ID="txtSourceIp" runat="server" MaxLength="45"
 placeholder="0.0.0.0/0 hoặc 203.0.113.10/32" />
<asp:Button ID="btnSave" runat="server" Text="Thêm quy tắc"
 CssClass="btn" OnClick="btnSave_Click" />
<asp:Button ID="btnCancelEdit" runat="server" Text="Hủy sửa" Visible="false"
 CssClass="btn ghost" OnClick="btnCancelEdit_Click" />
<p class="muted">0.0.0.0/0 nghĩa là mọi địa chỉ IPv4; hậu tố /32 nghĩa là đúng một IP.
Quy tắc ở trang này là mô phỏng, chưa áp lên firewall thật của máy.</p>
</div>

<div class="table-wrap"><asp:GridView ID="gv" runat="server" CssClass="data"
 AutoGenerateColumns="false" OnRowCommand="gv_RowCommand"
 OnRowDataBound="gv_RowDataBound" DataKeyNames="Id"
 EmptyDataText="Máy này chưa có quy tắc tường lửa nào. Thêm quy tắc đầu tiên ở biểu mẫu phía trên."><Columns>
<asp:BoundField DataField="Id" HeaderText="#" HtmlEncode="true" />
<asp:BoundField DataField="Port" HeaderText="Cổng" HtmlEncode="true" />
<asp:BoundField DataField="Protocol" HeaderText="Giao thức" HtmlEncode="true" />
<asp:TemplateField HeaderText="Hành động"><ItemTemplate>
<%# ActionBadge(Eval("Action")) %>
</ItemTemplate></asp:TemplateField>
<asp:BoundField DataField="SourceIp" HeaderText="IP nguồn" HtmlEncode="true" />
<asp:BoundField DataField="CreatedAt" HeaderText="Ngày tạo" DataFormatString="{0:dd/MM/yyyy HH:mm}" HtmlEncode="true" />
<asp:TemplateField HeaderText="Cảnh báo"><ItemTemplate>
<%# WarningBadge(Eval("Port"), Eval("Action"), Eval("SourceIp")) %>
</ItemTemplate></asp:TemplateField>
<asp:TemplateField HeaderText="Thao tác"><ItemTemplate>
<asp:Button ID="btnEdit" runat="server" Text="Sửa" CssClass="btn secondary btn-sm"
 CommandName="EditRule" CommandArgument='<%# Eval("Id") %>' />
<asp:Button ID="btnDelete" runat="server" Text="Xóa" CssClass="btn danger btn-sm"
 CommandName="DeleteRule" CommandArgument='<%# Eval("Id") %>'
 OnClientClick="return confirm('Xóa quy tắc tường lửa này?');" />
</ItemTemplate></asp:TemplateField></Columns></asp:GridView></div>
</asp:Panel>
</asp:Content>
