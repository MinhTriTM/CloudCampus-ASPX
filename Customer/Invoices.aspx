<%@ Page Title="Hóa đơn" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Invoices.aspx.cs" Inherits="CloudCampus.CustomerInvoices" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Hóa đơn - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">

<h2>Hóa đơn</h2>
<asp:GridView ID="gv" runat="server" CssClass="data" AutoGenerateColumns="false"><Columns>
<asp:BoundField DataField="InvoiceId" HeaderText="#" />
<asp:BoundField DataField="VmId" HeaderText="Máy" />
<asp:BoundField DataField="Amount" HeaderText="Số tiền" DataFormatString="{0:N0} đ" />
<asp:BoundField DataField="DiscountPercent" HeaderText="Giảm %" />
<asp:BoundField DataField="Status" HeaderText="Trạng thái" />
<asp:BoundField DataField="CreatedAt" HeaderText="Ngày" DataFormatString="{0:dd/MM/yyyy HH:mm}" />
</Columns></asp:GridView>
</asp:Content>
