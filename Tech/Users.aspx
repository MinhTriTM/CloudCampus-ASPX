<%@ Page Title="Tình trạng người dùng" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Users.aspx.cs" Inherits="CloudCampus.TechUsers" %>
<%@ Register Src="~/Tech/TechNav.ascx" TagPrefix="uc" TagName="TechNav" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Tình trạng người dùng - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<uc:TechNav runat="server" />
<div class="page-head"><h2>Tình trạng người dùng</h2></div>

<div class="filter-bar">
    <div class="field" style="flex:2;min-width:220px">
        <label>Tìm kiếm (Tên, Email, Mã KH, IP máy)</label>
        <asp:TextBox ID="txtSearch" runat="server" placeholder="VD: user@cloudcampus.local, KH-000003" />
    </div>
    <div class="field">
        <label>Trạng thái</label>
        <asp:DropDownList ID="ddlStatus" runat="server">
            <asp:ListItem Value="">Tất cả</asp:ListItem>
            <asp:ListItem Value="online">Đang Online</asp:ListItem>
            <asp:ListItem Value="offline">Offline</asp:ListItem>
            <asp:ListItem Value="locked">Đã khóa</asp:ListItem>
        </asp:DropDownList>
    </div>
    <asp:Button ID="btnFilter" runat="server" Text="Tìm &amp; Lọc" CssClass="btn secondary" OnClick="btnFilter_Click" />
</div>

<div class="table-wrap">
    <asp:GridView ID="gvUsers" runat="server" CssClass="data" AutoGenerateColumns="false" EmptyDataText="Không tìm thấy người dùng.">
        <Columns>
            <asp:TemplateField HeaderText="Mã KH">
                <ItemTemplate><code class="mono"><%# CloudCampus.EntityCode.CustomerCode(Convert.ToInt32(Eval("UserId"))) %></code></ItemTemplate>
            </asp:TemplateField>
            <asp:BoundField DataField="FullName" HeaderText="Họ tên" HtmlEncode="true" />
            <asp:BoundField DataField="Email" HeaderText="Email" HtmlEncode="true" />
            <asp:BoundField DataField="RoleName" HeaderText="Vai trò" HtmlEncode="true" />
            <asp:TemplateField HeaderText="Online / Offline">
                <ItemTemplate><%# FormatPresence(Eval("LastSeenAt")) %></ItemTemplate>
            </asp:TemplateField>
            <asp:TemplateField HeaderText="Tài khoản">
                <ItemTemplate><span class="badge <%# Convert.ToBoolean(Eval("IsActive")) ? "running" : "cancelled" %>"><%# Convert.ToBoolean(Eval("IsActive")) ? "Hoạt động" : "Đã khóa" %></span></ItemTemplate>
            </asp:TemplateField>
            <asp:BoundField DataField="Balance" HeaderText="Số dư ví (đ)" DataFormatString="{0:N0}" />
            <asp:BoundField DataField="RunningVms" HeaderText="Máy đang chạy" />
            <asp:BoundField DataField="OpenTickets" HeaderText="Ticket mở" />
        </Columns>
    </asp:GridView>
</div>
</asp:Content>
