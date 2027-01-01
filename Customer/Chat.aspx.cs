using System;
using System.Data.SqlClient;
using System.Web;
using System.Web.UI;

namespace CloudCampus
{
    public partial class CustomerChat : Page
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
            AuthHelper.RequireRole(Roles.Customer);
            if (!IsPostBack) { RequestToken.Get(ViewState); Bind(); }
        }

        private void ShowMsg(string text, bool ok)
        {
            lblMsg.Visible = true;
            lblMsg.CssClass = ok ? "msg-ok" : "msg-error";
            lblMsg.Text = HttpUtility.HtmlEncode(text);
        }

        // Chống bấm đúp/F5 gửi lại cùng postback (#22): token ViewState
        // của lần gửi đã xử lý được nhớ ở Session; gửi lại cùng token bị
        // bỏ qua. Sau mỗi lần gửi thành công token được Rotate.
        private bool IsDuplicatePost(string kind)
        {
            string token = RequestToken.Get(ViewState);
            string key = "ChatLastToken_" + kind;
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

        private void Bind()
        {
            var threads = DataAccess.Query(
                "SELECT ct.ThreadId, ct.Subject, ct.Status, ct.UpdatedAt, " +
                "ISNULL(t.FullName, N'Chưa phân công') AS TechName " +
                "FROM ChatThreads ct " +
                "LEFT JOIN Users t ON t.UserId=ct.AssignedTechUserId " +
                "WHERE ct.CustomerUserId=@uid " +
                "ORDER BY ct.UpdatedAt DESC, ct.ThreadId DESC",
                DataAccess.Param("@uid", CurrentUid));

            rptThreads.DataSource = threads;
            rptThreads.DataBind();
            lblNoThreads.Visible = threads.Rows.Count == 0;

            int tid = ActiveThreadId;
            if (tid <= 0 && threads.Rows.Count > 0)
            {
                pnlEmptyChat.Visible = true;
                pnlConversation.Visible = false;
                return;
            }

            if (tid <= 0)
            {
                pnlEmptyChat.Visible = true;
                pnlConversation.Visible = false;
                return;
            }

            var detail = DataAccess.Query(
                "SELECT ct.ThreadId, ct.Subject, ct.Status, ISNULL(t.FullName, N'Chưa phân công') AS TechName, " +
                "ISNULL(t.Email, '') AS TechEmail " +
                "FROM ChatThreads ct LEFT JOIN Users t ON t.UserId=ct.AssignedTechUserId " +
                "WHERE ct.ThreadId=@tid AND ct.CustomerUserId=@uid",
                DataAccess.Param("@tid", tid),
                DataAccess.Param("@uid", CurrentUid));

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
            lblAssignedTech.Text = HttpUtility.HtmlEncode(Convert.ToString(r["TechName"]));
            string st = Convert.ToString(r["Status"]);
            lblThreadStatus.Text = "<span class=\"badge " + ThreadStatusClass(st) + "\">" + HttpUtility.HtmlEncode(st) + "</span>";
            txtReply.Enabled = st != "Closed";
            btnSend.Enabled = st != "Closed";

            rptMessages.DataSource = DataAccess.Query(
                "SELECT m.MessageId, m.SenderUserId, m.SenderRole, m.Body, m.CreatedAt, u.FullName AS SenderName " +
                "FROM ChatMessages m JOIN Users u ON u.UserId=m.SenderUserId " +
                "WHERE m.ThreadId=@tid ORDER BY m.MessageId ASC",
                DataAccess.Param("@tid", tid));
            rptMessages.DataBind();
        }

        protected void btnNewThread_Click(object sender, EventArgs e)
        {
            string subject = txtSubject.Text.Trim();
            string body = txtFirstMsg.Text.Trim();
            if (subject.Length < 3 || body.Length < 2)
            {
                ShowMsg("Vui lòng nhập chủ đề và nội dung tin nhắn đầu tiên.", false);
                return;
            }
            if (subject.Length > 150 || body.Length > 1000)
            {
                ShowMsg("Chủ đề tối đa 150 ký tự, tin nhắn tối đa 1000 ký tự.", false);
                return;
            }
            if (IsDuplicatePost("create"))
            {
                ShowMsg("Yêu cầu tạo cuộc trò chuyện này đã được xử lý trước đó.", false);
                Bind();
                return;
            }

            // Một transaction cho chọn agent + tạo thread + tin đầu (#22):
            // applock tuần tự hóa các request tạo thread đồng thời để
            // workload đọc được đã gồm thread vừa tạo của request trước,
            // không dồn hết vào cùng một agent ít tải nhất.
            AgentCandidate agent = null;
            int threadId;
            using (var conn = DataAccess.CreateConnection())
            {
                conn.Open();
                using (var tx = conn.BeginTransaction())
                {
                    try
                    {
                        using (var cmd = new SqlCommand(
                            "DECLARE @r int; EXEC @r = sp_getapplock " +
                            "@Resource='CloudCampusChatAssign', @LockMode='Exclusive', " +
                            "@LockOwner='Transaction', @LockTimeout=5000; SELECT @r;", conn, tx))
                        {
                            int lockResult = Convert.ToInt32(cmd.ExecuteScalar());
                            if (lockResult < 0)
                                throw new InvalidOperationException("Không lấy được khóa phân công chat.");
                        }
                        agent = ChatAssignmentService.PickOptimalAgent();
                        object techIdObj = agent != null ? (object)agent.UserId : DBNull.Value;
                        using (var cmd = new SqlCommand(
                            "INSERT INTO ChatThreads(CustomerUserId, AssignedTechUserId, Subject, Status) " +
                            "OUTPUT INSERTED.ThreadId VALUES(@cid, @tid, @subj, 'Open')", conn, tx))
                        {
                            cmd.Parameters.AddWithValue("@cid", CurrentUid);
                            cmd.Parameters.AddWithValue("@tid", techIdObj);
                            cmd.Parameters.AddWithValue("@subj", subject);
                            threadId = Convert.ToInt32(cmd.ExecuteScalar());
                        }
                        using (var cmd = new SqlCommand(
                            "INSERT INTO ChatMessages(ThreadId, SenderUserId, SenderRole, Body) " +
                            "VALUES(@th, @uid, 'Customer', @body)", conn, tx))
                        {
                            cmd.Parameters.AddWithValue("@th", threadId);
                            cmd.Parameters.AddWithValue("@uid", CurrentUid);
                            cmd.Parameters.AddWithValue("@body", body);
                            cmd.ExecuteNonQuery();
                        }
                        tx.Commit();
                    }
                    catch
                    {
                        try { tx.Rollback(); } catch { }
                        throw;
                    }
                }
            }
            RequestToken.Rotate(ViewState);

            string assignInfo = agent != null
                ? agent.FullName + (agent.IsOnline ? " (Online" : " (Offline") + ", " + agent.ActiveChats + " chat đang mở)"
                : "chờ phân công";
            AuditLog.Write("ChatCreate", "Thread=" + threadId + "; Assigned=" + assignInfo);

            Response.Redirect("Chat.aspx?t=" + threadId, false);
            Context.ApplicationInstance.CompleteRequest();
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

            // Chèn có điều kiện ngay trong câu lệnh: thread của chính
            // khách và chưa Closed tại thời điểm ghi (#22).
            int inserted = DataAccess.Execute(
                "INSERT INTO ChatMessages(ThreadId, SenderUserId, SenderRole, Body) " +
                "SELECT @th, @uid, 'Customer', @body WHERE EXISTS (" +
                "SELECT 1 FROM ChatThreads WHERE ThreadId=@th " +
                "AND CustomerUserId=@uid AND Status<>'Closed')",
                DataAccess.Param("@th", tid),
                DataAccess.Param("@uid", CurrentUid),
                DataAccess.Param("@body", body));
            if (inserted != 1)
            {
                ShowMsg("Cuộc trò chuyện này đã đóng hoặc không thuộc về bạn.", false);
                Bind();
                return;
            }
            DataAccess.Execute(
                "UPDATE ChatThreads SET UpdatedAt=GETDATE() " +
                "WHERE ThreadId=@tid AND CustomerUserId=@uid AND Status<>'Closed'",
                DataAccess.Param("@tid", tid),
                DataAccess.Param("@uid", CurrentUid));
            RequestToken.Rotate(ViewState);
            txtReply.Text = "";
            Bind();
        }

        protected void btnRefresh_Click(object sender, EventArgs e) { Bind(); }
    }
}
