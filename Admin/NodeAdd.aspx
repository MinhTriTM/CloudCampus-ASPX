<%@ Page Title="Thêm node mới" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="NodeAdd.aspx.cs" Inherits="CloudCampus.AdminNodeAdd" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Thêm node mới - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<nav class="subnav" aria-label="Điều hướng quản trị"><a href="Dashboard.aspx">Tổng quan</a><a href="Plans.aspx">Gói</a><a href="Nodes.aspx" class="active">Node</a><a href="Users.aspx">Người dùng</a><a href="Coupons.aspx">Mã giảm giá</a><a href="Reports.aspx">Báo cáo</a></nav>
<div class="page-head-row">
    <div class="page-head">
        <h2>Thêm Node vật lý mới</h2>
    </div>
    <div class="page-actions">
        <a class="btn secondary btn-sm" href="Nodes.aspx">← Quay lại danh sách node</a>
    </div>
</div>

<asp:Label ID="lblMsg" runat="server" Visible="false" />

<div class="card" style="max-width:680px">
    <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px">
        <div>
            <label>Tên node</label>
            <asp:TextBox ID="txtName" runat="server" placeholder="VD: Node Cần Thơ 02" />
        </div>
        <div>
            <label>Vị trí</label>
            <asp:TextBox ID="txtLocation" runat="server" placeholder="VD: Phòng lab khu B" />
        </div>
    </div>

    <div style="display:grid;grid-template-columns:repeat(4, minmax(0,1fr));gap:12px">
        <div><label>CPU tổng</label><asp:TextBox ID="txtCpuTotal" runat="server" Text="16" TextMode="Number" /></div>
        <div><label>RAM tổng (GB)</label><asp:TextBox ID="txtRamTotalGb" runat="server" Text="64" TextMode="Number" /></div>
        <div><label>SSD tổng (GB)</label><asp:TextBox ID="txtSsdTotalGb" runat="server" Text="1000" TextMode="Number" /></div>
        <div><label>GPU tổng</label><asp:TextBox ID="txtGpuTotal" runat="server" Text="0" TextMode="Number" /></div>
    </div>

    <div style="display:flex;gap:10px;margin-top:10px;flex-wrap:wrap">
        <asp:Button ID="btnAdd" runat="server" Text="Thêm node" CssClass="btn" OnClick="btnAdd_Click" />
        <a class="btn secondary" href="Nodes.aspx">Hủy</a>
    </div>
</div>
</asp:Content>
