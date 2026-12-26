<%@ Page Title="Hỗ trợ" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Support.aspx.cs" Inherits="CloudCampus.CustomerSupport" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Hỗ trợ - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">

<div class="card"><h2>Gửi yêu cầu hỗ trợ</h2>
<label>Tiêu đề</label><asp:TextBox ID="txtTitle" runat="server" />
<label>Nội dung</label><asp:TextBox ID="txtContent" runat="server" TextMode="MultiLine" Rows="4" />
<label>Ảnh đính kèm (jpg/png, tối đa 2MB)</label>
<asp:FileUpload ID="fuImage" runat="server" />
<asp:Label ID="lblMsg" runat="server" Visible="false" />
<asp:Button ID="btnSend" runat="server" Text="Gửi" CssClass="btn" OnClick="btnSend_Click" /></div>
<h3>Yêu cầu của tôi</h3>
<asp:GridView ID="gv" runat="server" CssClass="data" AutoGenerateColumns="false"><Columns>
<asp:BoundField DataField="TicketId" HeaderText="#" />
<asp:BoundField DataField="Title" HeaderText="Tiêu đề" HtmlEncode="true" />
<asp:BoundField DataField="Status" HeaderText="Trạng thái" />
<asp:BoundField DataField="CreatedAt" HeaderText="Ngày gửi" DataFormatString="{0:dd/MM/yyyy HH:mm}" />
</Columns></asp:GridView>
</asp:Content>
