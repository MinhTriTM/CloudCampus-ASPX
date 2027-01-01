<%@ Page Title="Node kỹ thuật" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Nodes.aspx.cs" Inherits="CloudCampus.TechNodes" %>
<%@ Register Src="~/Tech/TechNav.ascx" TagPrefix="uc" TagName="TechNav" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Node kỹ thuật - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<uc:TechNav runat="server" />
<div class="page-head"><h2>Tài nguyên node</h2></div>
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
