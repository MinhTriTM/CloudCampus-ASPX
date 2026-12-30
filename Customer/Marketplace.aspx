<%@ Page Title="Ứng dụng một chạm" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Marketplace.aspx.cs" Inherits="CloudCampus.CustomerMarketplace" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Ứng dụng một chạm - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-head-row">
    <div class="page-head">
        <h2>Marketplace — Ứng dụng một chạm</h2>
        <p>Triển khai nhanh môi trường AI, cơ sở dữ liệu và ứng dụng web lên máy ảo đang chạy (mô phỏng ghi nhật ký cài đặt).</p>
    </div>
    <div class="page-actions">
        <a class="btn ghost btn-sm" href="MyMachines.aspx">Máy của tôi</a>
        <a class="btn btn-sm" href="Plans.aspx">Thuê thêm máy</a>
    </div>
</div>

<asp:Label ID="lblMsg" runat="server" Visible="false" />

<div class="filter-bar">
    <div class="field">
        <label>Chọn máy ảo đích (chỉ máy đang chạy)</label>
        <asp:DropDownList ID="ddlVm" runat="server" />
    </div>
    <div class="field">
        <label for="mpFilter">Tìm ứng dụng nhanh</label>
        <input type="text" id="mpFilter" placeholder="Gõ PyTorch, Jupyter, Ollama, WordPress, n8n..." autocomplete="off" />
    </div>
</div>

<div class="grid" id="mpGrid" style="margin-bottom:28px">
<asp:Repeater ID="rptApps" runat="server" OnItemCommand="rptApps_ItemCommand"><ItemTemplate>
    <div class="card app-card" data-search="<%#: Eval("Name") %> <%#: Eval("Category") %> <%#: Eval("Description") %>">
        <div class="app-card-head">
            <span class="app-ico" aria-hidden="true"><%#: Convert.ToString(Eval("Name")).Substring(0, 1).ToUpper() %></span>
            <div>
                <h3 style="margin:0"><%#: Eval("Name") %></h3>
                <span class="badge" style="margin-top:4px"><%#: Eval("Category") %></span>
            </div>
        </div>
        <p style="margin:4px 0"><%#: Eval("Description") %></p>
        <div class="spec-chips">
            <span>Cổng :<%#: Eval("Port") %></span>
            <span><%#: Eval("Requirement") %></span>
        </div>
        <asp:Button runat="server" Text="Cài đặt 1 chạm (mô phỏng)" CssClass="btn"
            CommandName="Install" CommandArgument='<%# Eval("Key") %>'
            OnClientClick="return confirm('Cài ứng dụng này lên máy đã chọn? (mô phỏng)');" />
    </div>
</ItemTemplate></asp:Repeater>
</div>

<h3>Lịch sử cài đặt gần đây</h3>
<div class="table-wrap">
    <asp:GridView ID="gvHistory" runat="server" CssClass="data" AutoGenerateColumns="false"
        EmptyDataText="Chưa cài ứng dụng nào. Chọn máy rồi bấm Cài đặt ở thẻ ứng dụng phía trên.">
        <Columns>
            <asp:BoundField DataField="CreatedAt" HeaderText="Thời gian" DataFormatString="{0:dd/MM/yyyy HH:mm}" HtmlEncode="true" />
            <asp:BoundField DataField="Detail" HeaderText="Chi tiết" HtmlEncode="true" />
        </Columns>
    </asp:GridView>
</div>

<script>
(function () {
    var inp = document.getElementById('mpFilter');
    if (!inp) return;
    inp.addEventListener('input', function () {
        var q = inp.value.trim().toLowerCase();
        document.querySelectorAll('#mpGrid .app-card').forEach(function (card) {
            var s = (card.getAttribute('data-search') || '').toLowerCase();
            card.style.display = (!q || s.indexOf(q) !== -1) ? '' : 'none';
        });
    });
})();
</script>
</asp:Content>
