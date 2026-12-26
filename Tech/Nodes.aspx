<%@ Page Title="Node kỹ thuật" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Nodes.aspx.cs" Inherits="CloudCampus.TechNodes" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Node kỹ thuật - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">

<p><a href="Nodes.aspx">Node</a> · <a href="Tickets.aspx">Ticket sự cố</a></p>
<h2>Tài nguyên node</h2>
<asp:GridView ID="gv" runat="server" CssClass="data" AutoGenerateColumns="false"><Columns>
<asp:BoundField DataField="Name" HeaderText="Node" HtmlEncode="true" />
<asp:BoundField DataField="Location" HeaderText="Vị trí" HtmlEncode="true" />
<asp:BoundField DataField="CpuUsed" HeaderText="CPU dùng" /><asp:BoundField DataField="CpuTotal" HeaderText="CPU tổng" />
<asp:BoundField DataField="RamUsedGb" HeaderText="RAM dùng (GB)" /><asp:BoundField DataField="RamTotalGb" HeaderText="RAM tổng" />
<asp:BoundField DataField="GpuUsed" HeaderText="GPU dùng" /><asp:BoundField DataField="GpuTotal" HeaderText="GPU tổng" />
<asp:BoundField DataField="IsActive" HeaderText="Hoạt động" /></Columns></asp:GridView>
</asp:Content>
