<%@ Page Title="Máy của tôi" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="MyMachines.aspx.cs" Inherits="CloudCampus.MyMachines" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Máy của tôi - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-head-row">
    <div class="page-head">
        <h2>Máy của tôi</h2>
        <p>Điều khiển nguồn, mở Console, cấu hình Tường lửa, gia hạn hoặc hủy máy (tự động hoàn tiền phần chưa dùng).</p>
    </div>
    <div class="page-actions">
        <a class="btn btn-sm" href="Plans.aspx">+ Thuê máy mới</a>
        <a class="btn secondary btn-sm" href="DockerGpu.aspx">Docker GPU</a>
        <a class="btn ghost btn-sm" href="Wallet.aspx">Nạp ví</a>
    </div>
</div>

<asp:Label ID="lblMsg" runat="server" Visible="false" />

<div class="table-wrap">
    <asp:GridView ID="gv" runat="server" CssClass="data" AutoGenerateColumns="false" OnRowCommand="gv_RowCommand" DataKeyNames="VmId">
        <Columns>
            <asp:TemplateField HeaderText="Mã máy">
                <ItemTemplate>
                    <code class="mono"><%# CloudCampus.EntityCode.MachineCode(Eval("VmId"), Eval("StartAt")) %></code>
                </ItemTemplate>
            </asp:TemplateField>
            <asp:BoundField DataField="PlanName" HeaderText="Gói" />
            <asp:BoundField DataField="IpAddress" HeaderText="IP" />
            <asp:BoundField DataField="OsName" HeaderText="HĐH" />
            <asp:TemplateField HeaderText="Trạng thái"><ItemTemplate>
                <span class="badge <%# Eval("Status").ToString().ToLower() %>"><%# Eval("Status") %></span>
            </ItemTemplate></asp:TemplateField>
            <asp:BoundField DataField="ExpireAt" HeaderText="Hết hạn" DataFormatString="{0:dd/MM/yyyy}" />
            <asp:TemplateField HeaderText="Quản trị máy"><ItemTemplate>
                <asp:HyperLink runat="server" Text="Chi tiết" CssClass="btn secondary btn-sm" NavigateUrl='<%# "MachineDetail.aspx?id=" + Eval("VmId") %>' />
                <asp:HyperLink runat="server" Text="Console" CssClass="btn ghost btn-sm" NavigateUrl='<%# "Console.aspx?id=" + Eval("VmId") %>' />
                <asp:HyperLink runat="server" Text="Snapshot" CssClass="btn ghost btn-sm" NavigateUrl='<%# "Snapshots.aspx?vm=" + Eval("VmId") %>' />
                <asp:HyperLink runat="server" Text="Tường lửa" CssClass="btn ghost btn-sm" NavigateUrl='<%# "Firewall.aspx?vm=" + Eval("VmId") %>' />
            </ItemTemplate></asp:TemplateField>
            <asp:TemplateField HeaderText="Thao tác"><ItemTemplate>
                <asp:Button runat="server" Text="Bật" CssClass="btn secondary btn-sm" CommandName="Start" CommandArgument='<%# Eval("VmId") %>' />
                <asp:Button runat="server" Text="Tắt" CssClass="btn secondary btn-sm" CommandName="Stop" CommandArgument='<%# Eval("VmId") %>' />
                <asp:Button runat="server" Text="Gia hạn 1T" CssClass="btn btn-sm" CommandName="Renew" CommandArgument='<%# Eval("VmId") %>' />
                <asp:Button runat="server" Text="Hủy" CssClass="btn danger btn-sm" CommandName="Cancel" CommandArgument='<%# Eval("VmId") %>'
                    OnClientClick="return confirm('Hủy máy và hoàn tiền phần chưa dùng?');" />
            </ItemTemplate></asp:TemplateField>
        </Columns>
    </asp:GridView>
</div>

<p class="muted">Chưa có máy nào? <a href="Plans.aspx">Thuê gói đầu tiên</a> bằng số dư ví nội bộ.</p>
</asp:Content>
