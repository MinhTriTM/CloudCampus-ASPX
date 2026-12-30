<%@ Page Title="Trung tâm Chat hỗ trợ" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Chat.aspx.cs" Inherits="CloudCampus.TechChat" %>
<%@ Register Src="~/Tech/TechNav.ascx" TagPrefix="uc" TagName="TechNav" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Chat hỗ trợ - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<uc:TechNav runat="server" />
<div class="page-head-row">
    <div class="page-head"><h2>Chat hỗ trợ khách hàng</h2></div>
    <asp:DropDownList ID="ddlFilter" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlFilter_Changed" CssClass="rpt-select">
        <asp:ListItem Value="mine" Text="Được giao cho tôi" />
        <asp:ListItem Value="all" Text="Tất cả hội thoại" />
        <asp:ListItem Value="open" Text="Đang mở (Open/InProgress)" />
    </asp:DropDownList>
</div>

<asp:Label ID="lblMsg" runat="server" Visible="false" />

<!-- Bảng tải công việc thuật toán phân công -->
<div class="card" style="margin-bottom:14px;padding:14px 18px">
    <h3 style="margin:0 0 10px;font-size:14.5px">Phân bổ tải công việc (Thuật toán Weighted Least-Load + Online Priority)</h3>
    <div class="table-wrap" style="margin-bottom:0">
        <asp:GridView ID="gvAgents" runat="server" CssClass="data" AutoGenerateColumns="false">
            <Columns>
                <asp:BoundField DataField="FullName" HeaderText="Nhân sự" HtmlEncode="true" />
                <asp:BoundField DataField="RoleName" HeaderText="Vai trò" HtmlEncode="true" />
                <asp:TemplateField HeaderText="Trạng thái">
                    <ItemTemplate><%# Convert.ToInt32(Eval("IsOnline")) == 1 ? "<span class=\"badge running\">● Online</span>" : "<span class=\"badge stopped\">● Offline</span>" %></ItemTemplate>
                </asp:TemplateField>
                <asp:BoundField DataField="ActiveChats" HeaderText="Chat đang mở" />
                <asp:BoundField DataField="OpenTickets" HeaderText="Ticket mở" />
                <asp:TemplateField HeaderText="Điểm tải (thấp = ưu tiên)">
                    <ItemTemplate><strong><%# CloudCampus.ChatAssignmentService.CalculateScore(Convert.ToInt32(Eval("IsOnline")) == 1, Convert.ToInt32(Eval("ActiveChats")), Convert.ToInt32(Eval("OpenTickets"))) %></strong></ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>
</div>

<div class="chat-layout">
    <div class="chat-sidebar card">
        <h3 style="margin:0 0 8px;font-size:14.5px">Danh sách hội thoại</h3>
        <div class="chat-thread-list">
            <asp:Repeater ID="rptThreads" runat="server">
                <ItemTemplate>
                    <a class='chat-thread-item <%# Convert.ToInt32(Eval("ThreadId")) == ActiveThreadId ? "active" : "" %>'
                       href='<%# "Chat.aspx?t=" + Eval("ThreadId") %>'>
                        <div class="cti-top">
                            <strong><%# HttpUtility.HtmlEncode(Eval("Subject")) %></strong>
                            <span class="badge <%# ThreadStatusClass(Eval("Status")) %>"><%# HttpUtility.HtmlEncode(Eval("Status")) %></span>
                        </div>
                        <div class="cti-sub">
                            <span><%# HttpUtility.HtmlEncode(Eval("CustomerName")) %></span>
                            <span><%# Convert.ToDateTime(Eval("UpdatedAt")).ToString("dd/MM HH:mm") %></span>
                        </div>
                        <div class="cti-sub" style="margin-top:2px">
                            <span>Phụ trách: <strong><%# HttpUtility.HtmlEncode(Eval("TechName")) %></strong></span>
                        </div>
                    </a>
                </ItemTemplate>
            </asp:Repeater>
            <asp:Label ID="lblNoThreads" runat="server" Visible="false" CssClass="muted" style="font-size:13px" Text="Không có cuộc trò chuyện nào." />
        </div>
    </div>

    <div class="chat-main card">
        <asp:Panel ID="pnlEmptyChat" runat="server" CssClass="chat-empty">
            <p class="muted">Chọn một cuộc trò chuyện ở bên trái để xem tin nhắn và trả lời khách hàng.</p>
        </asp:Panel>

        <asp:Panel ID="pnlConversation" runat="server" Visible="false" CssClass="chat-conv">
            <div class="chat-conv-head">
                <div>
                    <h3 style="margin:0;font-size:16px"><asp:Label ID="lblSubject" runat="server" /></h3>
                    <div class="muted" style="font-size:12.5px">
                        Khách: <strong><asp:Label ID="lblCustomer" runat="server" /></strong> ·
                        Phụ trách: <strong><asp:Label ID="lblAssignedTech" runat="server" /></strong> ·
                        <asp:Label ID="lblThreadStatus" runat="server" />
                    </div>
                </div>
                <div style="display:inline-flex;gap:6px;flex-wrap:wrap">
                    <asp:Button ID="btnInProgress" runat="server" Text="Đang xử lý" CssClass="btn secondary btn-sm" OnClick="btnInProgress_Click" />
                    <asp:Button ID="btnReassign" runat="server" Text="Chuyển người tối ưu" CssClass="btn ghost btn-sm" OnClick="btnReassign_Click" />
                    <asp:Button ID="btnClose" runat="server" Text="Đóng chat" CssClass="btn danger btn-sm" OnClick="btnClose_Click" />
                </div>
            </div>

            <div class="chat-messages">
                <asp:Repeater ID="rptMessages" runat="server">
                    <ItemTemplate>
                        <div class='chat-bubble-row <%# Convert.ToInt32(Eval("SenderUserId")) == CurrentUid ? "mine" : "theirs" %>'>
                            <div class="chat-bubble">
                                <div class="cb-meta">
                                    <strong><%# HttpUtility.HtmlEncode(Eval("SenderName")) %></strong>
                                    <span class="badge" style="font-size:10px;padding:1px 6px"><%# HttpUtility.HtmlEncode(Eval("SenderRole")) %></span>
                                    <span><%# Convert.ToDateTime(Eval("CreatedAt")).ToString("HH:mm dd/MM") %></span>
                                </div>
                                <div class="cb-body"><%# HttpUtility.HtmlEncode(Eval("Body")) %></div>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>

            <div class="chat-reply-bar">
                <asp:TextBox ID="txtReply" runat="server" MaxLength="1000" placeholder="Nhập phản hồi cho khách hàng..." CssClass="chat-reply-input" />
                <asp:Button ID="btnSend" runat="server" Text="Gửi trả lời" CssClass="btn btn-sm" OnClick="btnSend_Click" />
            </div>
        </asp:Panel>
    </div>
</div>
</asp:Content>
