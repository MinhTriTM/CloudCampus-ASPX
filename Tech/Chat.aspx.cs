using System;
using System.Web;
using System.Web.UI;

namespace CloudCampus
{
    public partial class TechChat : Page
    {
        protected int CurrentUid
        {
            get { return AuthHelper.CurrentUserId.Value; }
        }

        protected int ActiveThreadId
        {
            get
            {
                int id;
                return int.TryParse(Request.QueryString["t"], out id) ? id : 0;
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            AuthHelper.RequireRole(Roles.Technician, Roles.Admin);
            if (!IsPostBack)
            {
                RequestToken.Get(ViewState);
                if (AuthHelper.CurrentRole == Roles.Admin)
                    ddlFilter.SelectedValue = "all";
                Bind();
            }
        }

        private void ShowMsg(string text, bool ok)
        {
            lblMsg.Visible = true;
            lblMsg.CssClass = ok ? "msg-ok" : "msg-error";
            lblMsg.Text = HttpUtility.HtmlEncode(text);
        }

        private bool IsAdmin
        {
            get { return AuthHelper.CurrentRole == Roles.Admin; }
        }

        // Chống bấm đúp gửi lại cùng postback (#22), như phía Customer.
        private bool IsDuplicatePost(string kind)
        {
            string token = RequestToken.Get(ViewState);
            string key = "TechChatLastToken_" + kind;
            if (Convert.ToString(Session[key]) == token) return true;
            Session[key] = token;
            return false;
        }

        protected string ThreadStatusClass(object stObj)
        {
            string s = Convert.ToString(stObj);
            if (s == "InProgress") return "suspended";
            if (s == "Closed") return "stopped";
            return "running";
        }

        protected void ddlFilter_Changed(object sender, EventArgs e) { Bind(); }

        private void Bind()
        {
            gvAgents.DataSource = ChatAssignmentService.GetAgentWorkloadTable();
            gvAgents.DataBind();

            string f = ddlFilter.SelectedValue;
            string where = "";
            if (f == "mine") where = " WHERE ct.AssignedTechUserId=@uid";
            else if (f == "open") where = " WHERE ct.Status IN ('Open','InProgress')";

            var threads = DataAccess.Query(
                "SELECT ct.ThreadId, ct.Subject, ct.Status, ct.UpdatedAt, " +
                "c.FullName AS CustomerName, ISNULL(t.FullName, N'Chưa phân công') AS TechName " +
                "FROM ChatThreads ct " +
                "JOIN Users c ON c.UserId=ct.CustomerUserId " +
                "LEFT JOIN Users t ON t.UserId=ct.AssignedTechUserId" + where +
                " ORDER BY CASE ct.Status WHEN 'Open' THEN 0 WHEN 'InProgress' THEN 1 ELSE 2 END, ct.UpdatedAt DESC",
                DataAccess.Param("@uid", CurrentUid));

            rptThreads.DataSource = threads;
            rptThreads.DataBind();
            lblNoThreads.Visible = threads.Rows.Count == 0;

            int tid = ActiveThreadId;
            if (tid <= 0)
            {
                pnlEmptyChat.Visible = true;
                pnlConversation.Visible = false;
                return;
            }

            var detail = DataAccess.Query(
                "SELECT ct.ThreadId, ct.Subject, ct.Status, ct.AssignedTechUserId, " +
                "c.FullName AS CustomerName, c.Email AS CustomerEmail, " +
                "ISNULL(t.FullName, N'Chưa phân công') AS TechName " +
                "FROM ChatThreads ct " +
                "JOIN Users c ON c.UserId=ct.CustomerUserId " +
                "LEFT JOIN Users t ON t.UserId=ct.AssignedTechUserId " +
                "WHERE ct.ThreadId=@tid",
                DataAccess.Param("@tid", tid));

            if (detail.Rows.Count == 0)
            {
                pnlEmptyChat.Visible = true;
                pnlConversation.Visible = false;
                return;
            }

            var r = detail.Rows[0];
            pnlEmptyChat.Visible = false;
            pnlConversation.Visible = true;
            lblSubject.Text = HttpUtility.HtmlEncode(Convert.ToString(r["Subject"]));
            lblCustomer.Text = HttpUtility.HtmlEncode(Convert.ToString(r["CustomerName"]) + " (" + Convert.ToString(r["CustomerEmail"]) + ")");
            lblAssignedTech.Text = HttpUtility.HtmlEncode(Convert.ToString(r["TechName"]));
            string st = Convert.ToString(r["Status"]);
            lblThreadStatus.Text = "<span class=\"badge " + ThreadStatusClass(st) + "\">" + HttpUtility.HtmlEncode(st) + "</span>";
            btnClose.Text = st == "Closed" ? "Mở lại chat" : "Đóng chat";
            btnClose.CssClass = st == "Closed" ? "btn secondary btn-sm" : "btn danger btn-sm";
            // Chỉ người được phân công (hoặc Admin) mới thao tác (#22);
            // thread chưa phân công thì Tech nhận việc bằng nút Đang xử lý.
            bool unassigned = r["AssignedTechUserId"] == DBNull.Value;
            bool canAct = IsAdmin || unassigned ||
                Convert.ToInt32(r["AssignedTechUserId"]) == CurrentUid;
            txtReply.Enabled = canAct && st != "Closed";
            btnSend.Enabled = canAct && st != "Closed";
            btnInProgress.Enabled = canAct && st != "Closed";
            btnClose.Enabled = canAct;
            btnReassign.Enabled = canAct && st != "Closed";

            rptMessages.DataSource = DataAccess.Query(
                "SELECT m.MessageId, m.SenderUserId, m.SenderRole, m.Body, m.CreatedAt, u.FullName AS SenderName " +
                "FROM ChatMessages m JOIN Users u ON u.UserId=m.SenderUserId " +
                "WHERE m.ThreadId=@tid ORDER BY m.MessageId ASC",
                DataAccess.Param("@tid", tid));
            rptMessages.DataBind();
        }

        protected void btnSend_Click(object sender, EventArgs e)
        {
            int tid = ActiveThreadId;
            string body = txtReply.Text.Trim();
            if (tid <= 0 || body.Length == 0) return;
            if (body.Length > 1000)
            {
                ShowMsg("Tin nhắn tối đa 1000 ký tự.", false);
                return;
            }
            if (IsDuplicatePost("send" + tid))
            {
                ShowMsg("Tin nhắn này đã được gửi trước đó.", false);
                Bind();
                return;
            }

            // Chốt ở server (#22): thread tồn tại, chưa Closed, và người
            // gửi là assignee hoặc Admin — kiểm ngay trong câu INSERT.
            int inserted = DataAccess.Execute(
                "INSERT INTO ChatMessages(ThreadId, SenderUserId, SenderRole, Body) " +
                "SELECT @th, @uid, @role, @body WHERE EXISTS (" +
                "SELECT 1 FROM ChatThreads WHERE ThreadId=@th AND Status<>'Closed' " +
                "AND (AssignedTechUserId=@uid OR @isAdmin=1))",
                DataAccess.Param("@th", tid),
                DataAccess.Param("@uid", CurrentUid),
                DataAccess.Param("@role", AuthHelper.CurrentRole),
                DataAccess.Param("@body", body),
                DataAccess.Param("@isAdmin", IsAdmin ? 1 : 0));
            if (inserted != 1)
            {
                ShowMsg("Không gửi được: cuộc trò chuyện đã đóng hoặc không được phân công cho bạn.", false);
                Bind();
                return;
            }
            DataAccess.Execute(
                "UPDATE ChatThreads SET Status=CASE WHEN Status='Open' THEN 'InProgress' ELSE Status END, " +
                "UpdatedAt=GETDATE() WHERE ThreadId=@tid AND Status<>'Closed' " +
                "AND (AssignedTechUserId=@uid OR @isAdmin=1)",
                DataAccess.Param("@tid", tid),
                DataAccess.Param("@uid", CurrentUid),
                DataAccess.Param("@isAdmin", IsAdmin ? 1 : 0));
            RequestToken.Rotate(ViewState);
            txtReply.Text = "";
            Bind();
        }

        protected void btnInProgress_Click(object sender, EventArgs e)
        {
            int tid = ActiveThreadId;
            if (tid <= 0) return;
            int changed = DataAccess.Execute(
                "UPDATE ChatThreads SET Status='InProgress', " +
                "AssignedTechUserId=ISNULL(AssignedTechUserId,@uid), UpdatedAt=GETDATE() " +
                "WHERE ThreadId=@tid AND Status<>'Closed' " +
                "AND (AssignedTechUserId IS NULL OR AssignedTechUserId=@uid OR @isAdmin=1)",
                DataAccess.Param("@uid", CurrentUid), DataAccess.Param("@tid", tid),
                DataAccess.Param("@isAdmin", IsAdmin ? 1 : 0));
            ShowMsg(changed == 1
                ? "Đã chuyển trạng thái hội thoại sang Đang xử lý."
                : "Không nhận được: cuộc trò chuyện đã đóng hoặc thuộc về nhân sự khác.",
                changed == 1);
            Bind();
        }

        protected void btnClose_Click(object sender, EventArgs e)
        {
            int tid = ActiveThreadId;
            if (tid <= 0) return;
            int changed = DataAccess.Execute(
                "UPDATE ChatThreads SET Status=CASE WHEN Status='Closed' THEN 'Open' ELSE 'Closed' END, " +
                "UpdatedAt=GETDATE() WHERE ThreadId=@tid " +
                "AND (AssignedTechUserId IS NULL OR AssignedTechUserId=@uid OR @isAdmin=1)",
                DataAccess.Param("@tid", tid),
                DataAccess.Param("@uid", CurrentUid),
                DataAccess.Param("@isAdmin", IsAdmin ? 1 : 0));
            if (changed == 1) AuditLog.Write("ChatToggleStatus", "Thread=" + tid);
            ShowMsg(changed == 1
                ? "Đã cập nhật trạng thái cuộc trò chuyện."
                : "Không thao tác được: cuộc trò chuyện thuộc về nhân sự khác.",
                changed == 1);
            Bind();
        }

        protected void btnReassign_Click(object sender, EventArgs e)
        {
            int tid = ActiveThreadId;
            if (tid <= 0) return;
            var cur = DataAccess.Scalar("SELECT AssignedTechUserId FROM ChatThreads WHERE ThreadId=@tid",
                DataAccess.Param("@tid", tid));
            int excludeId = cur == null || cur == DBNull.Value ? 0 : Convert.ToInt32(cur);
            var next = ChatAssignmentService.PickOptimalAgent(excludeId);
            if (next == null)
            {
                ShowMsg("Không tìm thấy nhân sự phù hợp để chuyển giao.", false);
                return;
            }
            int changed = DataAccess.Execute(
                "UPDATE ChatThreads SET AssignedTechUserId=@newId, UpdatedAt=GETDATE() " +
                "WHERE ThreadId=@tid AND Status<>'Closed' " +
                "AND (AssignedTechUserId IS NULL OR AssignedTechUserId=@uid OR @isAdmin=1)",
                DataAccess.Param("@newId", next.UserId), DataAccess.Param("@tid", tid),
                DataAccess.Param("@uid", CurrentUid),
                DataAccess.Param("@isAdmin", IsAdmin ? 1 : 0));
            if (changed == 1)
                AuditLog.Write("ChatReassign", "Thread=" + tid + " -> " + next.Email + " (score=" + next.Score + ")");
            ShowMsg(changed == 1
                ? "Đã chuyển giao cho " + next.FullName + " (điểm tải: " + next.Score + ")."
                : "Không chuyển giao được: cuộc trò chuyện đã đóng hoặc thuộc về nhân sự khác.",
                changed == 1);
            Bind();
        }
    }
}
