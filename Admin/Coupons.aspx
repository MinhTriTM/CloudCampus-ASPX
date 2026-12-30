<%@ Page Title="Mã giảm giá" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Coupons.aspx.cs" Inherits="CloudCampus.AdminCoupons" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Mã giảm giá - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<nav class="subnav" aria-label="Điều hướng quản trị"><a href="Dashboard.aspx">Tổng quan</a><a href="Plans.aspx">Gói</a><a href="Nodes.aspx">Node</a><a href="Users.aspx">Người dùng</a><a href="Monitoring.aspx">Giám sát</a><a href="Coupons.aspx" class="active">Mã giảm giá</a><a href="Reports.aspx">Báo cáo</a><a href="AuditLogs.aspx">Nhật ký</a><a href="/Tech/Tickets.aspx">Ticket</a></nav>
<div class="page-head"><h2>Mã giảm giá</h2><p>Tạo mới, chỉnh sửa giới hạn lượt dùng hoặc ngừng hiệu lực mã khuyến mãi.</p></div>
<asp:Label ID="lblMsg" runat="server" Visible="false" />
<div class="card"><h3>Thêm mới</h3><label>Code</label><asp:TextBox ID="txtCode" runat="server" />
<label>DiscountPercent (1-100)</label><asp:TextBox ID="txtDiscountPercent" runat="server" />
<label>MaxUses</label><asp:TextBox ID="txtMaxUses" runat="server" />
<label>ExpiresAt (yyyy-MM-dd)</label><asp:TextBox ID="txtExpiresAt" runat="server" />
<asp:Button ID="btnAdd" runat="server" Text="Thêm" CssClass="btn" OnClick="btnAdd_Click" /></div>
<p>Bấm <strong>Sửa</strong> trên từng dòng để sửa trực tiếp. MaxUses không được nhỏ hơn số lượt đã dùng.</p>
<div class="table-wrap"><asp:GridView ID="gv" runat="server" CssClass="data" AutoGenerateColumns="false"
 DataKeyNames="CouponId" OnRowDeleting="gv_RowDeleting" OnRowEditing="gv_RowEditing"
 OnRowUpdating="gv_RowUpdating" OnRowCancelingEdit="gv_RowCancelingEdit"><Columns>
<asp:TemplateField HeaderText="Mã HT">
    <ItemTemplate>
        <code class="mono"><%# CloudCampus.EntityCode.CouponCode(Eval("CouponId")) %></code>
    </ItemTemplate>
</asp:TemplateField>
<asp:BoundField DataField="Code" HeaderText="Code" HtmlEncode="true" />
<asp:BoundField DataField="DiscountPercent" HeaderText="DiscountPercent" />
<asp:BoundField DataField="PlanId" HeaderText="PlanId (trống = mọi gói)" ReadOnly="true" />
<asp:BoundField DataField="MaxUses" HeaderText="MaxUses" />
<asp:BoundField DataField="UsedCount" HeaderText="UsedCount" ReadOnly="true" />
<asp:BoundField DataField="ExpiresAt" HeaderText="ExpiresAt" DataFormatString="{0:yyyy-MM-dd}" ApplyFormatInEditMode="true" />
<asp:CheckBoxField DataField="IsActive" HeaderText="Đang hoạt động" />
<asp:CommandField ShowEditButton="true" EditText="Sửa" UpdateText="Lưu" CancelText="Hủy"
 ButtonType="Button" ControlStyle-CssClass="btn secondary btn-sm" />
<asp:TemplateField HeaderText="Thao tác"><ItemTemplate>
<asp:Button runat="server" Text='<%# Convert.ToBoolean(Eval("IsActive")) ? "Ngừng" : "Kích hoạt" %>'
 CssClass='<%# Convert.ToBoolean(Eval("IsActive")) ? "btn ghost btn-sm" : "btn secondary btn-sm" %>'
 CommandName="Delete" /></ItemTemplate></asp:TemplateField>
</Columns></asp:GridView></div>
</asp:Content>
