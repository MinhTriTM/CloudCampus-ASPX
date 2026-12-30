<%@ Page Title="Chat hỗ trợ" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Chat.aspx.cs" Inherits="CloudCampus.CustomerChat" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Chat hỗ trợ - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-head-row">
    <div class="page-head"><h2>Chat hỗ trợ trực tuyến</h2></div>
    <div class="page-actions">
        <a class="btn ghost btn-sm" href="Support.aspx">Ticket hỗ trợ</a>
    </div>
</div>

<asp:Label ID="lblMsg" runat="server" Visible="false" />

<div class="chat-layout">
    <!-- Cột trái: tạo hội thoại + danh sách hội thoại -->
    <div class="chat-sidebar card">
        <h3 style="margin:0 0 10px;font-size:15px">Cuộc trò chuyện mới</h3>
        <asp:TextBox ID="txtSubject" runat="server" MaxLength="150" placeholder="Chủ đề (vd: Lỗi gia hạn, hoàn tiền...)" style="margin-bottom:8px" />
        <asp:TextBox ID="txtFirstMsg" runat="server" TextMode="MultiLine" Rows="2" MaxLength="1000" placeholder="Mô tả vấn đề cần hỗ trợ..." style="margin-bottom:8px" />
        <asp:Button ID="btnNewThread" runat="server" Text="Bắt đầu chat" CssClass="btn btn-sm" OnClick="btnNewThread_Click" style="width:100%" />

        <hr style="border:0;border-top:1px solid var(--outline-variant);margin:14px 0" />
        <h3 style="margin:0 0 8px;font-size:14px">Lịch sử chat</h3>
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
                            <span>KTV: <%# HttpUtility.HtmlEncode(Eval("TechName")) %></span>
                            <span><%# Convert.ToDateTime(Eval("UpdatedAt")).ToString("dd/MM HH:mm") %></span>
                        </div>
                    </a>
                </ItemTemplate>
            </asp:Repeater>
            <asp:Label ID="lblNoThreads" runat="server" Visible="false" CssClass="muted" style="font-size:13px" Text="Chưa có cuộc trò chuyện nào." />
        </div>
    </div>

    <!-- Cột phải: nội dung chat -->
    <div class="chat-main card">
        <asp:Panel ID="pnlEmptyChat" runat="server" CssClass="chat-empty">
            <p class="muted">Chọn một cuộc trò chuyện ở bên trái hoặc tạo cuộc trò chuyện mới để được phân công kỹ thuật viên tự động.</p>
        </asp:Panel>

        <asp:Panel ID="pnlConversation" runat="server" Visible="false" CssClass="chat-conv">
            <div class="chat-conv-head">
                <div>
                    <h3 style="margin:0;font-size:16px"><asp:Label ID="lblSubject" runat="server" /></h3>
                    <div class="muted" style="font-size:12.5px">
                        Phụ trách: <strong><asp:Label ID="lblAssignedTech" runat="server" /></strong> ·
                        <asp:Label ID="lblThreadStatus" runat="server" />
                    </div>
                </div>
                <asp:Button ID="btnRefresh" runat="server" Text="Làm mới" CssClass="btn ghost btn-sm" OnClick="btnRefresh_Click" CausesValidation="false" />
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
                <asp:TextBox ID="txtReply" runat="server" MaxLength="1000" placeholder="Nhập tin nhắn trả lời..." CssClass="chat-reply-input" />
                <asp:Button ID="btnSend" runat="server" Text="Gửi" CssClass="btn btn-sm" OnClick="btnSend_Click" />
            </div>
        </asp:Panel>
    </div>
</div>
</asp:Content>
