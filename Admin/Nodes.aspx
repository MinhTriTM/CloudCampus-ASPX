<%@ Page Title="Quản lý node" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Nodes.aspx.cs" Inherits="CloudCampus.AdminNodes" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Quản lý node - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<nav class="subnav" aria-label="Điều hướng quản trị"><a href="Dashboard.aspx">Tổng quan</a><a href="Plans.aspx">Gói</a><a href="Nodes.aspx" class="active">Node</a><a href="Users.aspx">Người dùng</a><a href="Coupons.aspx">Mã giảm giá</a><a href="Reports.aspx">Báo cáo</a></nav>
<div class="page-head"><h2>Quản lý Node vật lý</h2><p>Theo dõi và cấu hình tài nguyên CPU, RAM, SSD, GPU của các cụm máy chủ.</p></div>
<asp:Label ID="lblMsg" runat="server" Visible="false" />
<div class="card"><h3>Thêm mới</h3><label>Name</label><asp:TextBox ID="txtName" runat="server" />
<label>Location</label><asp:TextBox ID="txtLocation" runat="server" />
<label>CpuTotal</label><asp:TextBox ID="txtCpuTotal" runat="server" />
<label>RamTotalGb</label><asp:TextBox ID="txtRamTotalGb" runat="server" />
<label>SsdTotalGb</label><asp:TextBox ID="txtSsdTotalGb" runat="server" />
<label>GpuTotal</label><asp:TextBox ID="txtGpuTotal" runat="server" />
<asp:Button ID="btnAdd" runat="server" Text="Thêm" CssClass="btn" OnClick="btnAdd_Click" /></div>
<p>Bấm <strong>Sửa</strong> trên từng dòng để sửa trực tiếp. Tổng tài nguyên không được nhỏ hơn phần đang dùng.</p>
<div class="table-wrap"><asp:GridView ID="gv" runat="server" CssClass="data" AutoGenerateColumns="false"
 DataKeyNames="NodeId" OnRowDeleting="gv_RowDeleting" OnRowEditing="gv_RowEditing"
 OnRowUpdating="gv_RowUpdating" OnRowCancelingEdit="gv_RowCancelingEdit"><Columns>
<asp:BoundField DataField="NodeId" HeaderText="NodeId" ReadOnly="true" />
<asp:BoundField DataField="Name" HeaderText="Name" HtmlEncode="true" />
<asp:BoundField DataField="Location" HeaderText="Location" HtmlEncode="true" />
<asp:BoundField DataField="CpuTotal" HeaderText="CpuTotal" />
<asp:BoundField DataField="CpuUsed" HeaderText="CpuUsed" ReadOnly="true" />
<asp:BoundField DataField="RamTotalGb" HeaderText="RamTotalGb" />
<asp:BoundField DataField="RamUsedGb" HeaderText="RamUsedGb" ReadOnly="true" />
<asp:BoundField DataField="SsdTotalGb" HeaderText="SsdTotalGb" />
<asp:BoundField DataField="SsdUsedGb" HeaderText="SsdUsedGb" ReadOnly="true" />
<asp:BoundField DataField="GpuTotal" HeaderText="GpuTotal" />
<asp:BoundField DataField="GpuUsed" HeaderText="GpuUsed" ReadOnly="true" />
<asp:CheckBoxField DataField="IsActive" HeaderText="Đang hoạt động" />
<asp:CommandField ShowEditButton="true" EditText="Sửa" UpdateText="Lưu" CancelText="Hủy"
 ButtonType="Button" ControlStyle-CssClass="btn secondary btn-sm" />
<asp:TemplateField><ItemTemplate>
<asp:Button runat="server" Text="Xóa/Ngừng" CssClass="btn danger btn-sm" CommandName="Delete"
 OnClientClick="return confirm('Xác nhận?');" /></ItemTemplate></asp:TemplateField>
</Columns></asp:GridView></div>
</asp:Content>
