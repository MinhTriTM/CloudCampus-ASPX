<%@ Page Title="Xuất CSV" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="ExportCsv.aspx.cs" Inherits="CloudCampus.AdminExportCsv" %>
<%@ Register Src="~/Admin/AdminNav.ascx" TagPrefix="uc" TagName="AdminNav" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Xuất CSV - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<uc:AdminNav runat="server" />
<div class="page-head"><h2>Xuất dữ liệu CSV</h2>
<p>Tải báo cáo dạng CSV mở được bằng Excel (đã kèm BOM UTF-8 để hiển thị đúng tiếng Việt). Chỉ quản trị viên mới xuất được và mỗi lần xuất đều được ghi nhật ký.</p></div>
<div class="grid">
  <div class="card">
    <h3>Doanh thu theo tháng</h3>
    <p class="muted">Từ các hóa đơn đã thanh toán (Paid), gộp theo tháng. Cột: Month, Orders, Revenue.</p>
    <asp:Button ID="btnRevenue" runat="server" CssClass="btn" Text="Tải CSV doanh thu"
        CommandArgument="revenue" OnCommand="btnExport_Command" />
  </div>
  <div class="card">
    <h3>Giao dịch ví</h3>
    <p class="muted">Tối đa 5.000 giao dịch mới nhất kèm email người dùng. Cột: TransactionId, Email, Type, Amount, Note, CreatedAt.</p>
    <asp:Button ID="btnTransactions" runat="server" CssClass="btn" Text="Tải CSV giao dịch"
        CommandArgument="transactions" OnCommand="btnExport_Command" />
  </div>
  <div class="card">
    <h3>Người dùng</h3>
    <p class="muted">Danh sách người dùng kèm vai trò và số dư ví; tuyệt đối không chứa mật khẩu hay mã băm mật khẩu. Cột: UserId, Email, FullName, Phone, Role, IsActive, Balance, CreatedAt.</p>
    <asp:Button ID="btnUsers" runat="server" CssClass="btn" Text="Tải CSV người dùng"
        CommandArgument="users" OnCommand="btnExport_Command" />
  </div>
</div>
</asp:Content>
