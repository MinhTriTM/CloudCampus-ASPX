<%@ Page Title="Giới thiệu bạn bè" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Referral.aspx.cs" Inherits="CloudCampus.CustomerReferral" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Giới thiệu bạn bè - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-head">
    <h2>Chương trình Giới thiệu bạn bè</h2>
    <p>Chia sẻ đường dẫn giới thiệu cá nhân: bạn bè đăng ký qua link sẽ được ghi nhận vào thống kê tài khoản của bạn.</p>
</div>
<asp:Label ID="lblMsg" runat="server" Visible="false" />

<div class="kpi-grid">
    <div class="kpi kpi-indigo">
        <p class="kpi-label">Mã giới thiệu của bạn</p>
        <p class="kpi-value mono"><asp:Label ID="lblCode" runat="server" /></p>
        <p class="kpi-note">
            <button type="button" class="btn ghost btn-sm" style="margin-top:6px" onclick="ccCopyText(document.querySelector('[id$=lblCode]').textContent, 'mã giới thiệu')">Sao chép mã</button>
        </p>
    </div>
    <div class="kpi kpi-teal">
        <p class="kpi-label">Đã giới thiệu thành công</p>
        <p class="kpi-value"><asp:Label ID="lblCount" runat="server" /> người</p>
        <p class="kpi-note">Thưởng mô phỏng dự kiến: <strong><asp:Label ID="lblReward" runat="server" /> đ</strong> (theo cài đặt hệ thống).</p>
    </div>
</div>

<div class="card form-card">
    <h3>Link chia sẻ 1 chạm</h3>
    <label>Đường dẫn giới thiệu riêng của bạn</label>
    <div style="display:flex;gap:8px;align-items:center;flex-wrap:wrap">
        <asp:TextBox ID="txtLink" runat="server" ReadOnly="true" style="flex:1 1 260px;margin:6px 0" />
        <button type="button" class="btn" onclick="ccCopyText(document.querySelector('[id$=txtLink]').value, 'link giới thiệu')">Sao chép link</button>
    </div>
    <p class="muted" style="margin-top:8px">Gửi link này cho bạn bè; khi họ tạo tài khoản, hệ thống tự động liên kết người giới thiệu.</p>
</div>

<h3>Danh sách người bạn đã giới thiệu</h3>
<div class="table-wrap">
    <asp:GridView ID="gv" runat="server" CssClass="data" AutoGenerateColumns="false"
        EmptyDataText="Chưa có ai đăng ký qua link của bạn. Hãy chia sẻ link phía trên.">
        <Columns>
            <asp:BoundField DataField="FullName" HeaderText="Họ tên" HtmlEncode="true" />
            <asp:BoundField DataField="EmailMasked" HeaderText="Email (đã che)" HtmlEncode="true" />
            <asp:BoundField DataField="CreatedAt" HeaderText="Ngày đăng ký" DataFormatString="{0:dd/MM/yyyy}" HtmlEncode="true" />
        </Columns>
    </asp:GridView>
</div>
</asp:Content>
