<%@ Page Title="Snapshot" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Snapshots.aspx.cs" Inherits="CloudCampus.CustomerSnapshots" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Snapshot - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-head"><h2>Snapshot máy ảo</h2>
<p>Ảnh chụp trạng thái máy để khôi phục khi cần (bản demo là mô phỏng:
chỉ ghi siêu dữ liệu, không sao lưu đĩa thật). Mỗi máy tối đa 10 snapshot.</p></div>
<asp:Label ID="lblMsg" runat="server" Visible="false" />

<asp:Panel ID="pnlPick" runat="server" Visible="false" CssClass="card form-card">
<label>Chọn máy của bạn</label>
<asp:DropDownList ID="ddlVm" runat="server" />
<asp:Button ID="btnOpen" runat="server" Text="Xem snapshot" CssClass="btn" OnClick="btnOpen_Click" />
<p class="muted">Chưa có máy nào? <a href="Plans.aspx">Thuê gói đầu tiên</a> bằng số dư ví.</p>
</asp:Panel>

<asp:Panel ID="pnlDetail" runat="server" Visible="false">
<p><a href="MyMachines.aspx">← Máy của tôi</a> ·
<asp:HyperLink ID="hlDetail" runat="server" Text="Chi tiết máy" /> ·
<asp:HyperLink ID="hlConsole" runat="server" Text="Console" /></p>
<div class="card"><h3>Máy <asp:Label ID="lblVmId" runat="server" /> —
<asp:Label ID="lblPlanName" runat="server" /></h3>
<p>Trạng thái: <asp:Label ID="lblStatus" runat="server" /> ·
Hệ điều hành: <asp:Label ID="lblOs" runat="server" /> ·
SSD gói: <asp:Label ID="lblSsd" runat="server" /> GB ·
Hết hạn: <asp:Label ID="lblExpireAt" runat="server" /></p></div>

<div class="card form-card">
<label>Tên snapshot</label>
<asp:TextBox ID="txtName" runat="server" MaxLength="100"
 placeholder="Ví dụ: Trước khi cài Docker, Bản nộp đồ án" />
<asp:Button ID="btnCreate" runat="server" Text="Tạo snapshot (mô phỏng)"
 CssClass="btn" OnClick="btnCreate_Click" />
<p class="muted">Dung lượng snapshot được ước lượng mô phỏng từ SSD của gói.
Snapshot không thay thế sao lưu dữ liệu quan trọng ra ngoài hệ thống.</p>
</div>

<div class="table-wrap"><asp:GridView ID="gv" runat="server" CssClass="data"
 AutoGenerateColumns="false" OnRowCommand="gv_RowCommand" DataKeyNames="Id"
 EmptyDataText="Máy này chưa có snapshot nào. Tạo snapshot đầu tiên ở biểu mẫu phía trên."><Columns>
<asp:BoundField DataField="Id" HeaderText="#" />
<asp:BoundField DataField="Name" HeaderText="Tên snapshot" HtmlEncode="true" />
<asp:BoundField DataField="SizeGB" HeaderText="Dung lượng (GB)" DataFormatString="{0:N2}" HtmlEncode="true" />
<asp:BoundField DataField="CreatedAt" HeaderText="Ngày tạo" DataFormatString="{0:dd/MM/yyyy HH:mm}" HtmlEncode="true" />
<asp:TemplateField HeaderText="Thao tác"><ItemTemplate>
<asp:Button runat="server" Text="Xóa" CssClass="btn danger btn-sm" CommandName="DeleteSnap"
 CommandArgument='<%# Eval("Id") %>'
 OnClientClick="return confirm('Xóa snapshot này? Thao tác không khôi phục được.');" />
</ItemTemplate></asp:TemplateField></Columns></asp:GridView></div>
</asp:Panel>
</asp:Content>
