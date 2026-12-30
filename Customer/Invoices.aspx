<%@ Page Title="Hóa đơn" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Invoices.aspx.cs" Inherits="CloudCampus.CustomerInvoices" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Hóa đơn - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-head"><h2>Hóa đơn</h2>
<p>Các lần thuê/gia hạn máy của bạn, kèm mã đơn hàng và mức giảm giá đã áp dụng.</p></div>
<div class="table-wrap"><asp:GridView ID="gv" runat="server" CssClass="data" AutoGenerateColumns="false"><Columns>
<asp:TemplateField HeaderText="Mã đơn hàng">
    <ItemTemplate>
        <code class="mono"><%# FormatOrderCode(Eval("InvoiceId"), Eval("CreatedAt")) %></code>
    </ItemTemplate>
</asp:TemplateField>
<asp:BoundField DataField="VmId" HeaderText="Máy" />
<asp:BoundField DataField="Amount" HeaderText="Số tiền" DataFormatString="{0:N0} đ" />
<asp:BoundField DataField="DiscountPercent" HeaderText="Giảm %" />
<asp:TemplateField HeaderText="Trạng thái"><ItemTemplate>
<span class="badge <%# Eval("Status").ToString().ToLower() %>"><%# Eval("Status") %></span>
</ItemTemplate></asp:TemplateField>
<asp:BoundField DataField="CreatedAt" HeaderText="Ngày" DataFormatString="{0:dd/MM/yyyy HH:mm}" />
</Columns></asp:GridView></div>
</asp:Content>
