<%@ Page Title="Ví" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Wallet.aspx.cs" Inherits="CloudCampus.CustomerWallet" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Ví - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-head"><h2>Ví của tôi</h2>
<p>Số dư dùng để thuê và gia hạn máy; nạp tiền là mô phỏng cho bản demo.</p></div>
<div class="card wallet-hero">
<p class="kpi-label">Số dư hiện tại</p>
<p class="price"><asp:Label ID="lblBalance" runat="server" /></p>
<p class="kpi-note">Thuê/gia hạn trừ trực tiếp vào ví, hủy máy hoàn phần chưa dùng.</p>
</div>
<div class="card form-card"><h3>Nạp tiền mô phỏng</h3>
<p><asp:Label ID="lblMsg" runat="server" Visible="false" /></p>
<p class="muted">Nạp nhanh theo mệnh giá (mô phỏng):</p>
<div class="denom-row">
<asp:Button ID="btnDenom50k" runat="server" Text="50.000 đ" CssClass="btn secondary" CommandName="Denom" CommandArgument="50000" OnCommand="btnDenom_Command" />
<asp:Button ID="btnDenom100k" runat="server" Text="100.000 đ" CssClass="btn secondary" CommandName="Denom" CommandArgument="100000" OnCommand="btnDenom_Command" />
<asp:Button ID="btnDenom200k" runat="server" Text="200.000 đ" CssClass="btn secondary" CommandName="Denom" CommandArgument="200000" OnCommand="btnDenom_Command" />
<asp:Button ID="btnDenom500k" runat="server" Text="500.000 đ" CssClass="btn secondary" CommandName="Denom" CommandArgument="500000" OnCommand="btnDenom_Command" />
<asp:Button ID="btnDenom1tr" runat="server" Text="1.000.000 đ" CssClass="btn secondary" CommandName="Denom" CommandArgument="1000000" OnCommand="btnDenom_Command" />
</div>
<label>Số tiền nạp (VNĐ)</label>
<asp:TextBox ID="txtAmount" runat="server" TextMode="Number" />
<asp:Button ID="btnDeposit" runat="server" Text="Nạp tiền" CssClass="btn" OnClick="btnDeposit_Click" /></div>
<h3>Lịch sử giao dịch</h3>
<div class="table-wrap"><asp:GridView ID="gv" runat="server" CssClass="data" AutoGenerateColumns="false"><Columns>
<asp:BoundField DataField="CreatedAt" HeaderText="Thời gian" DataFormatString="{0:dd/MM/yyyy HH:mm}" />
<asp:BoundField DataField="Type" HeaderText="Loại" />
<asp:BoundField DataField="Amount" HeaderText="Số tiền" DataFormatString="{0:N0} đ" />
<asp:BoundField DataField="Note" HeaderText="Ghi chú" HtmlEncode="true" />
</Columns></asp:GridView></div>
</asp:Content>
