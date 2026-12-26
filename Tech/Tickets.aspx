<%@ Page Title="Ticket sự cố" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Tickets.aspx.cs" Inherits="CloudCampus.TechTickets" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Ticket sự cố - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">

<p><a href="Nodes.aspx">Node</a> · <a href="Tickets.aspx">Ticket sự cố</a></p>
<h2>Ticket hỗ trợ</h2>
<asp:GridView ID="gv" runat="server" CssClass="data" AutoGenerateColumns="false"
 OnRowCommand="gv_RowCommand"><Columns>
<asp:BoundField DataField="TicketId" HeaderText="#" />
<asp:BoundField DataField="Title" HeaderText="Tiêu đề" HtmlEncode="true" />
<asp:BoundField DataField="Content" HeaderText="Nội dung" HtmlEncode="true" />
<asp:BoundField DataField="Status" HeaderText="Trạng thái" />
<asp:TemplateField><ItemTemplate>
<asp:Button runat="server" Text="Nhận xử lý" CssClass="btn secondary" CommandName="Take" CommandArgument='<%# Eval("TicketId") %>' />
<asp:Button runat="server" Text="Đã xong" CssClass="btn" CommandName="Resolve" CommandArgument='<%# Eval("TicketId") %>' />
</ItemTemplate></asp:TemplateField></Columns></asp:GridView>
</asp:Content>
