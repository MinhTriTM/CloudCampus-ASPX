<%@ Page Title="Tình trạng gói dịch vụ" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Plans.aspx.cs" Inherits="CloudCampus.TechPlans" %>
<%@ Register Src="~/Tech/TechNav.ascx" TagPrefix="uc" TagName="TechNav" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Tình trạng gói - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<uc:TechNav runat="server" />
<div class="page-head"><h2>Tình trạng gói dịch vụ</h2></div>

<div class="table-wrap">
    <asp:GridView ID="gvPlans" runat="server" CssClass="data" AutoGenerateColumns="false" EmptyDataText="Chưa có gói nào.">
        <Columns>
            <asp:TemplateField HeaderText="Mã gói">
                <ItemTemplate><code class="mono"><%# CloudCampus.EntityCode.PlanCode(Eval("PlanId")) %></code></ItemTemplate>
            </asp:TemplateField>
            <asp:BoundField DataField="Name" HeaderText="Tên gói" HtmlEncode="true" />
            <asp:BoundField DataField="Category" HeaderText="Loại" HtmlEncode="true" />
            <asp:TemplateField HeaderText="Chu kỳ">
                <ItemTemplate><%# CloudCampus.PlanPricing.NormalizeCycle(Eval("BillingCycle")) == "Yearly" ? "Năm" : "Tháng" %></ItemTemplate>
            </asp:TemplateField>
            <asp:BoundField DataField="PricePerMonth" HeaderText="Giá gốc (đ)" DataFormatString="{0:N0}" />
            <asp:BoundField DataField="SalePercent" HeaderText="Sale %" />
            <asp:TemplateField HeaderText="Giá bán hiện tại">
                <ItemTemplate><strong><%# FormatFinal(Eval("PricePerMonth"), Eval("SalePercent"), Eval("BillingCycle")) %></strong></ItemTemplate>
            </asp:TemplateField>
            <asp:BoundField DataField="ActiveVms" HeaderText="Máy đang chạy" />
            <asp:TemplateField HeaderText="Trạng thái">
                <ItemTemplate><%# CloudCampus.PlanPricing.PlanStatusBadge(CloudCampus.PlanPricing.NormalizePlanStatus(Eval("PlanStatus"), Eval("IsActive"))) %></ItemTemplate>
            </asp:TemplateField>
            <asp:TemplateField HeaderText="Slot tài nguyên">
                <ItemTemplate><%# CloudCampus.PlanPricing.SlotBadge(Container.DataItem) %></ItemTemplate>
            </asp:TemplateField>
        </Columns>
    </asp:GridView>
</div>
</asp:Content>
