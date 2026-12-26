<%@ Page Title="Mã giảm giá" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Coupons.aspx.cs" Inherits="CloudCampus.AdminCoupons" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Mã giảm giá - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<p><a href="Dashboard.aspx">Tổng quan</a> · <a href="Plans.aspx">Gói</a> ·
<a href="Nodes.aspx">Node</a> · <a href="Users.aspx">Người dùng</a> ·
<a href="Coupons.aspx">Mã giảm giá</a> · <a href="Reports.aspx">Báo cáo</a></p>
<h2>Mã giảm giá</h2>
<asp:Label ID="lblMsg" runat="server" Visible="false" />
<div class="card"><h3>Thêm mới</h3><label>Code</label><asp:TextBox ID="txtCode" runat="server" />
<label>DiscountPercent (1-100)</label><asp:TextBox ID="txtDiscountPercent" runat="server" />
<label>MaxUses</label><asp:TextBox ID="txtMaxUses" runat="server" />
<label>ExpiresAt (yyyy-MM-dd)</label><asp:TextBox ID="txtExpiresAt" runat="server" />
<asp:Button ID="btnAdd" runat="server" Text="Thêm" CssClass="btn" OnClick="btnAdd_Click" /></div>
<p>Bấm <strong>Sửa</strong> trên từng dòng để sửa trực tiếp. MaxUses không được nhỏ hơn số lượt đã dùng.</p>
<asp:GridView ID="gv" runat="server" CssClass="data" AutoGenerateColumns="false"
 DataKeyNames="CouponId" OnRowDeleting="gv_RowDeleting" OnRowEditing="gv_RowEditing"
 OnRowUpdating="gv_RowUpdating" OnRowCancelingEdit="gv_RowCancelingEdit"><Columns>
<asp:BoundField DataField="CouponId" HeaderText="CouponId" ReadOnly="true" />
<asp:BoundField DataField="Code" HeaderText="Code" HtmlEncode="true" />
<asp:BoundField DataField="DiscountPercent" HeaderText="DiscountPercent" />
<asp:BoundField DataField="PlanId" HeaderText="PlanId (trống = mọi gói)" ReadOnly="true" />
<asp:BoundField DataField="MaxUses" HeaderText="MaxUses" />
<asp:BoundField DataField="UsedCount" HeaderText="UsedCount" ReadOnly="true" />
<asp:BoundField DataField="ExpiresAt" HeaderText="ExpiresAt" DataFormatString="{0:yyyy-MM-dd}" ApplyFormatInEditMode="true" />
<asp:CheckBoxField DataField="IsActive" HeaderText="Đang hoạt động" />
<asp:CommandField ShowEditButton="true" EditText="Sửa" UpdateText="Lưu" CancelText="Hủy"
 ButtonType="Button" ControlStyle-CssClass="btn secondary" />
<asp:TemplateField><ItemTemplate>
<asp:Button runat="server" Text="Xóa/Ngừng" CssClass="btn danger" CommandName="Delete"
 OnClientClick="return confirm('Xác nhận?');" /></ItemTemplate></asp:TemplateField>
</Columns></asp:GridView>
</asp:Content>
