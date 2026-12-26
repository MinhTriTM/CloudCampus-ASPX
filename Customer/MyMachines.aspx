<%@ Page Title="Máy của tôi" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="MyMachines.aspx.cs" Inherits="CloudCampus.MyMachines" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Máy của tôi - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">

<h2>Máy của tôi</h2><asp:Label ID="lblMsg" runat="server" Visible="false" />
<asp:GridView ID="gv" runat="server" CssClass="data" AutoGenerateColumns="false"
 OnRowCommand="gv_RowCommand" DataKeyNames="VmId"><Columns>
<asp:BoundField DataField="VmId" HeaderText="#" />
<asp:BoundField DataField="PlanName" HeaderText="Gói" />
<asp:BoundField DataField="IpAddress" HeaderText="IP" />
<asp:BoundField DataField="OsName" HeaderText="HĐH" />
<asp:TemplateField HeaderText="Trạng thái"><ItemTemplate>
<span class="badge <%# Eval("Status").ToString().ToLower() %>"><%# Eval("Status") %></span>
</ItemTemplate></asp:TemplateField>
<asp:BoundField DataField="ExpireAt" HeaderText="Hết hạn" DataFormatString="{0:dd/MM/yyyy}" />
<asp:TemplateField HeaderText="Chi tiết"><ItemTemplate>
<asp:HyperLink runat="server" Text="Xem chi tiết" CssClass="btn secondary"
 NavigateUrl='<%# "MachineDetail.aspx?id=" + Eval("VmId") %>' />
</ItemTemplate></asp:TemplateField>
<asp:TemplateField HeaderText="Thao tác"><ItemTemplate>
<asp:Button runat="server" Text="Bật" CssClass="btn secondary" CommandName="Start" CommandArgument='<%# Eval("VmId") %>' />
<asp:Button runat="server" Text="Tắt" CssClass="btn secondary" CommandName="Stop" CommandArgument='<%# Eval("VmId") %>' />
<asp:Button runat="server" Text="Gia hạn 1 tháng" CssClass="btn" CommandName="Renew" CommandArgument='<%# Eval("VmId") %>' />
<asp:Button runat="server" Text="Hủy" CssClass="btn danger" CommandName="Cancel" CommandArgument='<%# Eval("VmId") %>'
 OnClientClick="return confirm('Hủy máy và hoàn tiền phần chưa dùng?');" />
</ItemTemplate></asp:TemplateField></Columns></asp:GridView>
</asp:Content>
