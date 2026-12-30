<%@ Page Title="Tường lửa" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Firewall.aspx.cs" Inherits="CloudCampus.CustomerFirewall" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Tường lửa - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-head">
    <h2>Tường lửa máy ảo</h2>
    <p>Quản lý quy tắc cho phép/chặn kết nối tới máy theo cổng, giao thức và IP nguồn (bản demo ghi trực tiếp vào CSDL, tối đa 50 quy tắc/máy).</p>
</div>
<asp:Label ID="lblMsg" runat="server" Visible="false" />

<asp:Panel ID="pnlPick" runat="server" Visible="false" CssClass="card form-card">
    <label>Chọn máy của bạn</label>
    <asp:DropDownList ID="ddlVm" runat="server" />
    <asp:Button ID="btnOpen" runat="server" Text="Mở bảng tường lửa" CssClass="btn" OnClick="btnOpen_Click" />
    <p class="muted" style="margin-top:12px">Chưa có máy nào? <a href="Plans.aspx">Thuê gói đầu tiên</a> bằng số dư ví.</p>
</asp:Panel>

<asp:Panel ID="pnlDetail" runat="server" Visible="false">
    <div class="page-actions" style="margin-bottom:18px">
        <a class="btn ghost btn-sm" href="MyMachines.aspx">← Máy của tôi</a>
        <asp:HyperLink ID="hlDetail" runat="server" Text="Chi tiết máy" CssClass="btn secondary btn-sm" />
        <asp:HyperLink ID="hlConsole" runat="server" Text="Console" CssClass="btn secondary btn-sm" />
        <asp:HyperLink ID="hlSnapshots" runat="server" Text="Snapshot" CssClass="btn secondary btn-sm" />
    </div>

    <div class="card">
        <h3>Máy #<asp:Label ID="lblVmId" runat="server" /> — <asp:Label ID="lblPlanName" runat="server" /></h3>
        <div class="spec-chips">
            <span>Trạng thái: <asp:Label ID="lblStatus" runat="server" /></span>
            <span>HĐH: <asp:Label ID="lblOs" runat="server" /></span>
            <span>Hết hạn: <asp:Label ID="lblExpireAt" runat="server" /></span>
        </div>
    </div>

    <div class="card form-card">
        <h3><asp:Label ID="lblFormTitle" runat="server" Text="Thêm quy tắc mới" /></h3>
        <div class="warn-box">
            <strong>⚠ Cảnh báo bảo mật:</strong>
            Không mở cổng quản trị <strong>22 (SSH)</strong> hoặc <strong>3389 (RDP)</strong> cho <strong>0.0.0.0/0</strong>. Hãy giới hạn đúng IP cá nhân như <code>203.0.113.10/32</code>.
        </div>

        <div class="preset-bar" aria-label="Điền nhanh mẫu quy tắc phổ biến">
            <span class="preset-label">Mẫu 1 chạm:</span>
            <button type="button" class="preset-chip" onclick="ccFillFirewall(443,'TCP','Allow','0.0.0.0/0')">HTTPS :443</button>
            <button type="button" class="preset-chip" onclick="ccFillFirewall(80,'TCP','Allow','0.0.0.0/0')">HTTP :80</button>
            <button type="button" class="preset-chip" onclick="ccFillFirewall(8888,'TCP','Allow','203.0.113.10/32')">Jupyter :8888 (/32)</button>
            <button type="button" class="preset-chip" onclick="ccFillFirewall(8080,'TCP','Allow','0.0.0.0/0')">API :8080</button>
            <button type="button" class="preset-chip warn-chip" onclick="ccFillFirewall(22,'TCP','Allow','203.0.113.10/32')">SSH :22 (IP riêng)</button>
            <button type="button" class="preset-chip warn-chip" onclick="ccFillFirewall(3306,'TCP','Deny','0.0.0.0/0')">Chặn MySQL :3306</button>
        </div>

        <asp:Label ID="lblFormNote" runat="server" Visible="false" CssClass="msg-info"
            Text="Máy đã hủy (Cancelled): không thêm/sửa được quy tắc, nhưng vẫn xóa được quy tắc cũ." />
        <label>Cổng (1–65535)</label>
        <asp:TextBox ID="txtPort" runat="server" MaxLength="5" placeholder="Ví dụ: 443" />
        <label>Giao thức</label>
        <asp:DropDownList ID="ddlProtocol" runat="server">
            <asp:ListItem Value="TCP" Text="TCP" />
            <asp:ListItem Value="UDP" Text="UDP" />
        </asp:DropDownList>
        <label>Hành động</label>
        <asp:DropDownList ID="ddlAction" runat="server">
            <asp:ListItem Value="Allow" Text="Cho phép" />
            <asp:ListItem Value="Deny" Text="Chặn" />
        </asp:DropDownList>
        <label>IP nguồn (IPv4 hoặc IPv4/CIDR)</label>
        <asp:TextBox ID="txtSourceIp" runat="server" MaxLength="45" placeholder="0.0.0.0/0 hoặc 203.0.113.10/32" />
        <div style="display:flex;gap:8px;flex-wrap:wrap">
            <asp:Button ID="btnSave" runat="server" Text="Thêm quy tắc" CssClass="btn" OnClick="btnSave_Click" />
            <asp:Button ID="btnCancelEdit" runat="server" Text="Hủy sửa" Visible="false" CssClass="btn ghost" OnClick="btnCancelEdit_Click" />
        </div>
        <p class="muted" style="margin-top:12px"><code>0.0.0.0/0</code> nghĩa là mọi địa chỉ IPv4; hậu tố <code>/32</code> nghĩa là đúng một IP cụ thể.</p>
    </div>

    <div class="table-wrap">
        <asp:GridView ID="gv" runat="server" CssClass="data" AutoGenerateColumns="false"
            OnRowCommand="gv_RowCommand" OnRowDataBound="gv_RowDataBound" DataKeyNames="Id"
            EmptyDataText="Máy này chưa có quy tắc tường lửa nào. Thêm quy tắc đầu tiên ở biểu mẫu phía trên.">
            <Columns>
                <asp:BoundField DataField="Id" HeaderText="#" HtmlEncode="true" />
                <asp:BoundField DataField="Port" HeaderText="Cổng" HtmlEncode="true" />
                <asp:BoundField DataField="Protocol" HeaderText="Giao thức" HtmlEncode="true" />
                <asp:TemplateField HeaderText="Hành động"><ItemTemplate><%# ActionBadge(Eval("Action")) %></ItemTemplate></asp:TemplateField>
                <asp:BoundField DataField="SourceIp" HeaderText="IP nguồn" HtmlEncode="true" />
                <asp:BoundField DataField="CreatedAt" HeaderText="Ngày tạo" DataFormatString="{0:dd/MM/yyyy HH:mm}" HtmlEncode="true" />
                <asp:TemplateField HeaderText="Cảnh báo"><ItemTemplate><%# WarningBadge(Eval("Port"), Eval("Action"), Eval("SourceIp")) %></ItemTemplate></asp:TemplateField>
                <asp:TemplateField HeaderText="Thao tác"><ItemTemplate>
                    <asp:Button ID="btnEdit" runat="server" Text="Sửa" CssClass="btn secondary btn-sm" CommandName="EditRule" CommandArgument='<%# Eval("Id") %>' />
                    <asp:Button ID="btnDelete" runat="server" Text="Xóa" CssClass="btn danger btn-sm" CommandName="DeleteRule" CommandArgument='<%# Eval("Id") %>' OnClientClick="return confirm('Xóa quy tắc tường lửa này?');" />
                </ItemTemplate></asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>
</asp:Panel>
</asp:Content>
