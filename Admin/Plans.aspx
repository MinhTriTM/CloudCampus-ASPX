<%@ Page Title="Quản lý gói" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Plans.aspx.cs" Inherits="CloudCampus.AdminPlans" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Quản lý gói - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<nav class="subnav" aria-label="Điều hướng quản trị"><a href="Dashboard.aspx">Tổng quan</a><a href="Plans.aspx" class="active">Gói</a><a href="Nodes.aspx">Node</a><a href="Users.aspx">Người dùng</a><a href="Coupons.aspx">Mã giảm giá</a><a href="Reports.aspx">Báo cáo</a></nav>
<div class="page-head"><h2>Quản lý gói dịch vụ</h2><p>Thêm mới, điều chỉnh cấu hình, giá theo giờ/tháng và trạng thái mở bán.</p></div>
<asp:Label ID="lblMsg" runat="server" Visible="false" />
<div class="card"><h3>Thêm mới</h3><label>Name</label><asp:TextBox ID="txtName" runat="server" />
<label>Category (VPS/GPU/Storage/API)</label><asp:TextBox ID="txtCategory" runat="server" />
<label>CpuCores</label><asp:TextBox ID="txtCpuCores" runat="server" />
<label>RamGb</label><asp:TextBox ID="txtRamGb" runat="server" />
<label>SsdGb</label><asp:TextBox ID="txtSsdGb" runat="server" />
<label>GpuCount</label><asp:TextBox ID="txtGpuCount" runat="server" />
<label>PricePerHour</label><asp:TextBox ID="txtPricePerHour" runat="server" />
<label>PricePerMonth</label><asp:TextBox ID="txtPricePerMonth" runat="server" />
<asp:Button ID="btnAdd" runat="server" Text="Thêm" CssClass="btn" OnClick="btnAdd_Click" /></div>
<p>Bấm <strong>Sửa</strong> trên từng dòng để sửa trực tiếp, rồi <strong>Lưu</strong> hoặc <strong>Hủy</strong>.</p>
<div class="table-wrap"><asp:GridView ID="gv" runat="server" CssClass="data" AutoGenerateColumns="false"
 DataKeyNames="PlanId" OnRowDeleting="gv_RowDeleting" OnRowEditing="gv_RowEditing"
 OnRowUpdating="gv_RowUpdating" OnRowCancelingEdit="gv_RowCancelingEdit"><Columns>
<asp:BoundField DataField="PlanId" HeaderText="PlanId" ReadOnly="true" />
<asp:BoundField DataField="Name" HeaderText="Name" HtmlEncode="true" />
<asp:BoundField DataField="Category" HeaderText="Category" HtmlEncode="true" />
<asp:BoundField DataField="CpuCores" HeaderText="CpuCores" />
<asp:BoundField DataField="RamGb" HeaderText="RamGb" />
<asp:BoundField DataField="SsdGb" HeaderText="SsdGb" />
<asp:BoundField DataField="GpuCount" HeaderText="GpuCount" />
<asp:BoundField DataField="PricePerHour" HeaderText="PricePerHour" />
<asp:BoundField DataField="PricePerMonth" HeaderText="PricePerMonth" />
<asp:BoundField DataField="Description" HeaderText="Description" HtmlEncode="true" />
<asp:CheckBoxField DataField="IsActive" HeaderText="Đang bán" />
<asp:CommandField ShowEditButton="true" EditText="Sửa" UpdateText="Lưu" CancelText="Hủy"
 ButtonType="Button" ControlStyle-CssClass="btn secondary btn-sm" />
<asp:TemplateField><ItemTemplate>
<asp:Button runat="server" Text="Xóa/Ngừng" CssClass="btn danger btn-sm" CommandName="Delete"
 OnClientClick="return confirm('Xác nhận?');" /></ItemTemplate></asp:TemplateField>
</Columns></asp:GridView></div>
</asp:Content>
