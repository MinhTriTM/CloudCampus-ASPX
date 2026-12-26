<%@ Page Title="Docker GPU theo giờ" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="DockerGpu.aspx.cs" Inherits="CloudCampus.CustomerDockerGpu" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Docker GPU theo giờ - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-head"><h2>Docker GPU — thuê container GPU theo giờ</h2>
<p>Chọn image AI có sẵn (PyTorch, TensorFlow, JupyterLab, Ollama), gói GPU và số giờ;
hệ thống trừ ví một lần cho toàn bộ số giờ đã chọn và cấp một máy GPU mô phỏng.</p></div>

<div class="warn-box">
<strong>Giới hạn của bản demo (nói thẳng):</strong>
giá hiển thị là <strong>giá mô phỏng theo giờ</strong>, trừ vào ví nội bộ, không phải tiền thật.
Container là <strong>mô phỏng — không chạy Docker thật</strong>, không có terminal hay tiến trình
GPU thật; hệ thống chỉ ghi máy, giao dịch và nhật ký để kiểm chứng.
Khi <strong>hết giờ, máy không tự xóa và không tự trả tài nguyên</strong>: bạn cần vào
<a href="MyMachines.aspx">Máy của tôi</a> hủy máy để trả CPU/RAM/SSD/GPU về node.
</div>

<asp:Panel ID="pnlMsg" runat="server" Visible="false">
<asp:Label ID="lblMsg" runat="server" />
<asp:HyperLink ID="hlMyMachines" runat="server" NavigateUrl="MyMachines.aspx"
 Text="Xem ở Máy của tôi" Visible="false" />
<asp:HyperLink ID="hlConsole" runat="server" Text="Mở Console của máy" Visible="false" />
</asp:Panel>

<div class="kpi-grid">
<div class="kpi">
<p class="kpi-label">Số dư ví</p>
<p class="kpi-value"><asp:Label ID="lblBalance" runat="server" /></p>
<p class="kpi-note">Thuê Docker GPU trừ trực tiếp vào ví.
<a href="Wallet.aspx">Nạp tiền mô phỏng</a></p>
</div>
</div>

<h3>Gói GPU đang bán (giá mô phỏng theo giờ)</h3>
<div class="table-wrap"><asp:GridView ID="gvPlans" runat="server" CssClass="data"
 AutoGenerateColumns="false"
 EmptyDataText="Hiện chưa có gói GPU nào đang bán. Vui lòng quay lại sau hoặc xem các gói khác ở trang Gói dịch vụ."><Columns>
<asp:BoundField DataField="Name" HeaderText="Gói GPU" HtmlEncode="true" />
<asp:BoundField DataField="CpuCores" HeaderText="CPU (core)" HtmlEncode="true" />
<asp:BoundField DataField="RamGb" HeaderText="RAM (GB)" HtmlEncode="true" />
<asp:BoundField DataField="SsdGb" HeaderText="SSD (GB)" HtmlEncode="true" />
<asp:BoundField DataField="GpuCount" HeaderText="GPU" HtmlEncode="true" />
<asp:BoundField DataField="PricePerHour" HeaderText="Giá mô phỏng/giờ"
 DataFormatString="{0:N0} đ/giờ" HtmlEncode="true" />
<asp:BoundField DataField="Description" HeaderText="Mô tả" HtmlEncode="true" />
</Columns></asp:GridView></div>

<div class="card form-card"><h3>Thuê container GPU mô phỏng</h3>
<label>Image</label>
<asp:DropDownList ID="ddlImage" runat="server" />
<label>Gói GPU</label>
<asp:DropDownList ID="ddlPlan" runat="server" />
<label>Số giờ thuê</label>
<asp:DropDownList ID="ddlHours" runat="server" />
<p class="muted">Tổng tiền = giá/giờ của gói × số giờ, trừ một lần khi thuê.
Hết giờ máy không tự xóa — nhớ hủy máy ở Máy của tôi để trả tài nguyên.</p>
<asp:Button ID="btnRent" runat="server" Text="Thuê Docker GPU (mô phỏng)" CssClass="btn"
 OnClick="btnRent_Click"
 OnClientClick="return confirm('Thuê container GPU mô phỏng và trừ ví theo số giờ đã chọn?');" />
</div>

<h3>Lịch sử thuê Docker GPU của bạn</h3>
<div class="table-wrap"><asp:GridView ID="gvHistory" runat="server" CssClass="data"
 AutoGenerateColumns="false"
 EmptyDataText="Bạn chưa thuê Docker GPU lần nào. Chọn image, gói GPU và số giờ ở biểu mẫu phía trên để thuê lần đầu."><Columns>
<asp:BoundField DataField="CreatedAt" HeaderText="Thời gian"
 DataFormatString="{0:dd/MM/yyyy HH:mm}" HtmlEncode="true" />
<asp:BoundField DataField="Note" HeaderText="Chi tiết" HtmlEncode="true" />
<asp:BoundField DataField="Amount" HeaderText="Số tiền"
 DataFormatString="{0:N0} đ" HtmlEncode="true" />
</Columns></asp:GridView></div>
</asp:Content>
