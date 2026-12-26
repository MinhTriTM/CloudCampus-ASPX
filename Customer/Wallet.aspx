<%@ Page Title="Ví" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Wallet.aspx.cs" Inherits="CloudCampus.CustomerWallet" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Ví - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">

<div class="card"><h2>Ví của tôi</h2>
<p class="price"><asp:Label ID="lblBalance" runat="server" /></p>
<label>Nạp tiền mô phỏng (VNĐ)</label>
<asp:TextBox ID="txtAmount" runat="server" TextMode="Number" />
<asp:Button ID="btnDeposit" runat="server" Text="Nạp tiền" CssClass="btn" OnClick="btnDeposit_Click" /></div>
<h3>Lịch sử giao dịch</h3>
<asp:GridView ID="gv" runat="server" CssClass="data" AutoGenerateColumns="false"><Columns>
<asp:BoundField DataField="CreatedAt" HeaderText="Thời gian" DataFormatString="{0:dd/MM/yyyy HH:mm}" />
<asp:BoundField DataField="Type" HeaderText="Loại" />
<asp:BoundField DataField="Amount" HeaderText="Số tiền" DataFormatString="{0:N0} đ" />
<asp:BoundField DataField="Note" HeaderText="Ghi chú" HtmlEncode="true" />
</Columns></asp:GridView>
</asp:Content>
