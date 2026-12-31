<%@ Page Title="Báo cáo" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Reports.aspx.cs" Inherits="CloudCampus.AdminReports" %>
<%@ Register Src="~/Admin/AdminNav.ascx" TagPrefix="uc" TagName="AdminNav" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Báo cáo - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<uc:AdminNav runat="server" />
<div class="print-only-head" aria-hidden="true">
    <img src="/Content/images/logo-full.png?v=1" alt="CloudCampus" style="height:56px;width:auto" />
    <div>
        <strong>BÁO CÁO DOANH THU CLOUDCAMPUS</strong>
        <div>Ngày in: <%= DateTime.Now.ToString("dd/MM/yyyy HH:mm") %></div>
    </div>
</div>
<div class="page-head-row">
    <div class="page-head"><h2>Báo cáo doanh thu</h2></div>
    <div class="rpt-controls no-print">
        <asp:DropDownList ID="ddlPeriod" runat="server" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed" CssClass="rpt-select" aria-label="Chọn theo tháng hoặc năm">
            <asp:ListItem Value="month" Text="Theo tháng" />
            <asp:ListItem Value="year" Text="Theo năm" />
        </asp:DropDownList>
        <asp:DropDownList ID="ddlView" runat="server" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed" CssClass="rpt-select" aria-label="Chọn kiểu hiển thị">
            <asp:ListItem Value="chart" Text="Xem dạng biểu đồ" />
            <asp:ListItem Value="table" Text="Xem dạng bảng Excel" />
        </asp:DropDownList>
        <asp:Button ID="btnExportCsv" runat="server" Text="Xuất Excel (.csv)" CssClass="btn secondary btn-sm" OnClick="btnExportCsv_Click" />
        <button type="button" class="btn btn-sm" onclick="window.print()">In báo cáo</button>
    </div>
</div>

<div class="kpi-grid" style="margin-bottom:14px">
    <div class="kpi kpi-indigo"><p class="kpi-label">Tổng doanh thu ròng</p><p class="kpi-value"><asp:Label ID="lblSumRevenue" runat="server" /></p></div>
    <div class="kpi kpi-teal"><p class="kpi-label">Tổng đơn hàng</p><p class="kpi-value"><asp:Label ID="lblSumOrders" runat="server" /></p></div>
    <div class="kpi"><p class="kpi-label"><asp:Label ID="lblAvgLabel" runat="server" Text="Trung bình / kỳ" /></p><p class="kpi-value"><asp:Label ID="lblAvgRevenue" runat="server" /></p></div>
</div>

<asp:Panel ID="pnlChart" runat="server" CssClass="card" style="margin-bottom:20px">
    <h3 style="margin-top:0"><asp:Label ID="lblChartTitle" runat="server" /></h3>
    <asp:Literal ID="litRevenueChart" runat="server" />
</asp:Panel>

<asp:Panel ID="pnlExcel" runat="server" Visible="false" style="margin-bottom:20px">
    <h3><asp:Label ID="lblTableTitle" runat="server" /></h3>
    <div class="table-wrap">
        <asp:GridView ID="gvRevenue" runat="server" CssClass="data excel-grid" AutoGenerateColumns="false"
            EmptyDataText="Chưa có dữ liệu doanh thu.">
            <Columns>
                <asp:TemplateField HeaderText="#">
                    <ItemTemplate><%# Container.DataItemIndex + 1 %></ItemTemplate>
                </asp:TemplateField>
                <asp:BoundField DataField="Period" HeaderText="Kỳ (Tháng / Năm)" />
                <asp:BoundField DataField="Orders" HeaderText="Số đơn hàng" DataFormatString="{0:N0}" />
                <asp:BoundField DataField="Revenue" HeaderText="Doanh thu ròng (đ)" DataFormatString="{0:N0}" />
            </Columns>
        </asp:GridView>
    </div>
</asp:Panel>

<h3>Gói được thuê nhiều nhất</h3>
<div class="table-wrap"><asp:GridView ID="gvPlan" runat="server" CssClass="data" AutoGenerateColumns="false"><Columns>
<asp:BoundField DataField="Name" HeaderText="Gói" HtmlEncode="true" />
<asp:BoundField DataField="Rentals" HeaderText="Lượt thuê" /></Columns></asp:GridView></div>
<h3>Tỉ lệ sử dụng node</h3>
<div class="table-wrap"><asp:GridView ID="gvNode" runat="server" CssClass="data" AutoGenerateColumns="false"><Columns>
<asp:BoundField DataField="Name" HeaderText="Node" HtmlEncode="true" />
<asp:BoundField DataField="CpuUsed" HeaderText="CPU dùng" />
<asp:BoundField DataField="CpuTotal" HeaderText="CPU tổng" />
<asp:BoundField DataField="GpuUsed" HeaderText="GPU dùng" />
<asp:BoundField DataField="GpuTotal" HeaderText="GPU tổng" /></Columns></asp:GridView></div>
</asp:Content>
