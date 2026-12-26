<%@ Page Title="Node kỹ thuật" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Nodes.aspx.cs" Inherits="CloudCampus.TechNodes" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Node kỹ thuật - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<nav class="subnav"><a href="Nodes.aspx" class="active">Node</a><a href="Tickets.aspx">Ticket sự cố</a></nav>
<div class="page-head"><h2>Tài nguyên node</h2>
<p>Mức sử dụng CPU/RAM/GPU của từng node vật lý trong hệ thống.</p></div>
<div class="table-wrap"><asp:GridView ID="gv" runat="server" CssClass="data" AutoGenerateColumns="false"><Columns>
<asp:BoundField DataField="Name" HeaderText="Node" HtmlEncode="true" />
<asp:BoundField DataField="Location" HeaderText="Vị trí" HtmlEncode="true" />
<asp:BoundField DataField="CpuUsed" HeaderText="CPU dùng" /><asp:BoundField DataField="CpuTotal" HeaderText="CPU tổng" />
<asp:BoundField DataField="RamUsedGb" HeaderText="RAM dùng (GB)" /><asp:BoundField DataField="RamTotalGb" HeaderText="RAM tổng" />
<asp:BoundField DataField="GpuUsed" HeaderText="GPU dùng" /><asp:BoundField DataField="GpuTotal" HeaderText="GPU tổng" />
<asp:TemplateField HeaderText="Hoạt động"><ItemTemplate>
<span class="badge <%# Eval("IsActive").ToString().ToLower() %>"><%# Eval("IsActive") %></span>
</ItemTemplate></asp:TemplateField></Columns></asp:GridView></div>
</asp:Content>
