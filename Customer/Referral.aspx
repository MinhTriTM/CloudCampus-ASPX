<%@ Page Title="Giới thiệu bạn bè" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Referral.aspx.cs" Inherits="CloudCampus.CustomerReferral" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Giới thiệu bạn bè - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-head"><h2>Giới thiệu bạn bè</h2>
<p>Chia sẻ link giới thiệu của bạn: bạn bè đăng ký qua link sẽ được ghi nhận
là người bạn giới thiệu. Bản demo ghi nhận thống kê mô phỏng, chưa cộng
thưởng vào ví thật.</p></div>
<asp:Label ID="lblMsg" runat="server" Visible="false" />

<div class="grid">
<div class="card"><h3>Mã giới thiệu của bạn</h3>
<p class="price"><asp:Label ID="lblCode" runat="server" /></p>
<p class="muted">Mã suy ra từ tài khoản của bạn, dùng lại cho mọi lần chia sẻ.</p></div>
<div class="card"><h3>Đã giới thiệu</h3>
<p class="price"><asp:Label ID="lblCount" runat="server" /> người</p>
<p class="muted">Thưởng mô phỏng dự kiến: <asp:Label ID="lblReward" runat="server" /> đ
(theo mức thưởng trong cài đặt hệ thống, chưa cộng vào ví ở bản demo).</p></div>
</div>

<div class="card form-card">
<label>Link giới thiệu</label>
<asp:TextBox ID="txtLink" runat="server" ReadOnly="true" />
<p class="muted">Gửi link này cho bạn bè; khi họ đăng ký, hệ thống tự ghi nhận
người giới thiệu là bạn.</p>
</div>

<h3>Người bạn đã giới thiệu</h3>
<div class="table-wrap"><asp:GridView ID="gv" runat="server" CssClass="data"
 AutoGenerateColumns="false"
 EmptyDataText="Chưa có ai đăng ký qua link của bạn. Hãy chia sẻ link phía trên."><Columns>
<asp:BoundField DataField="FullName" HeaderText="Họ tên" HtmlEncode="true" />
<asp:BoundField DataField="EmailMasked" HeaderText="Email (đã che)" HtmlEncode="true" />
<asp:BoundField DataField="CreatedAt" HeaderText="Ngày đăng ký" DataFormatString="{0:dd/MM/yyyy}" HtmlEncode="true" />
</Columns></asp:GridView></div>
</asp:Content>
