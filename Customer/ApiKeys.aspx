<%@ Page Title="API keys" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="ApiKeys.aspx.cs" Inherits="CloudCampus.CustomerApiKeys" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">API keys - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-head">
    <h2>API Keys</h2>
    <p>Tạo khóa xác thực gọi API CloudCampus (tối đa 10 key hoạt động). Hệ thống chỉ lưu bản băm SHA-256, không bao giờ lưu khóa gốc.</p>
</div>

<asp:Label ID="lblMsg" runat="server" Visible="false" />

<%-- EnableViewState=false: key gốc không được lưu vào ViewState của trang. --%>
<asp:Panel ID="pnlNewKey" runat="server" Visible="false" EnableViewState="false" CssClass="card form-card">
    <p class="msg-error">Hãy sao chép key dưới đây ngay bây giờ: khóa gốc chỉ hiển thị duy nhất một lần và không thể xem lại sau khi rời trang.</p>
    <div class="secret-key-box">
        <code><asp:Label ID="lblNewKey" runat="server" EnableViewState="false" /></code>
        <button type="button" class="btn btn-sm" onclick="ccCopyText(document.querySelector('[id$=lblNewKey]').textContent, 'API Key')">Sao chép Key</button>
    </div>
</asp:Panel>

<div class="card form-card">
    <h3>Tạo API Key mới</h3>
    <label>Tên gợi nhớ cho key</label>
    <asp:TextBox ID="txtName" runat="server" MaxLength="100" placeholder="Ví dụ: Đồ án nhóm AI, Script backup tự động" />
    <asp:Button ID="btnCreate" runat="server" Text="Khởi tạo API key" CssClass="btn" OnClick="btnCreate_Click" />
</div>

<div class="table-wrap">
    <asp:GridView ID="gv" runat="server" CssClass="data" AutoGenerateColumns="false"
        OnRowCommand="gv_RowCommand" DataKeyNames="Id"
        EmptyDataText="Chưa có API key nào. Tạo key đầu tiên ở biểu mẫu phía trên.">
        <Columns>
            <asp:BoundField DataField="Name" HeaderText="Tên" HtmlEncode="true" />
            <asp:BoundField DataField="Prefix" HeaderText="Prefix" HtmlEncode="true" />
            <asp:TemplateField HeaderText="Trạng thái"><ItemTemplate>
                <span class="badge <%# Convert.ToBoolean(Eval("IsActive")) ? "active" : "inactive" %>"><%# Convert.ToBoolean(Eval("IsActive")) ? "Đang hoạt động" : "Đã thu hồi" %></span>
            </ItemTemplate></asp:TemplateField>
            <asp:BoundField DataField="CreatedAt" HeaderText="Ngày tạo" DataFormatString="{0:dd/MM/yyyy HH:mm}" HtmlEncode="true" />
            <asp:BoundField DataField="LastUsedAt" HeaderText="Dùng gần nhất" DataFormatString="{0:dd/MM/yyyy HH:mm}" NullDisplayText="Chưa dùng" HtmlEncode="true" />
            <asp:TemplateField HeaderText="Thao tác"><ItemTemplate>
                <asp:Button runat="server" Text="Thu hồi" CssClass="btn danger btn-sm" CommandName="Revoke"
                    CommandArgument='<%# Eval("Id") %>' Visible='<%# Convert.ToBoolean(Eval("IsActive")) %>'
                    OnClientClick="return confirm('Thu hồi key này? Ứng dụng đang dùng key sẽ không gọi API được nữa.');" />
            </ItemTemplate></asp:TemplateField>
        </Columns>
    </asp:GridView>
</div>
</asp:Content>
