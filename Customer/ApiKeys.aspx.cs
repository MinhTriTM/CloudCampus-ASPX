using System;
using System.Security.Cryptography;
using System.Text;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CloudCampus
{
    public partial class CustomerApiKeys : Page
    {
        private const int MaxActiveKeys = 10;

        protected void Page_Load(object sender, EventArgs e)
        {
            AuthHelper.RequireRole(Roles.Customer);
            if (!IsPostBack) Bind();
        }

        private void Bind()
        {
            // UserId luôn lấy từ session, không nhận từ URL/form (chống IDOR).
            // Không SELECT KeyHash: trang danh sách không bao giờ cần tới hash.
            gv.DataSource = DataAccess.Query(
                "SELECT Id, Name, Prefix, IsActive, CreatedAt, LastUsedAt " +
                "FROM ApiKeys WHERE UserId=@uid ORDER BY Id DESC",
                DataAccess.Param("@uid", AuthHelper.CurrentUserId.Value));
            gv.DataBind();
        }

        protected void btnCreate_Click(object sender, EventArgs e)
        {
            string name = txtName.Text.Trim();
            if (name.Length < 1 || name.Length > 100)
            { ShowMsg("Tên key phải từ 1 đến 100 ký tự.", false); return; }

            // Sinh key bằng bộ sinh ngẫu nhiên mật mã học: cc_live_ + 32 byte
            // ngẫu nhiên mã hoá base64url (43 ký tự). Chỉ hash SHA-256 (hex,
            // 64 ký tự) của toàn bộ key được lưu vào database.
            var bytes = new byte[32];
            using (var rng = RandomNumberGenerator.Create())
                rng.GetBytes(bytes);
            string key = "cc_live_" + Convert.ToBase64String(bytes)
                .TrimEnd('=').Replace('+', '-').Replace('/', '_');
            string prefix = key.Substring(0, "cc_live_".Length + 6) + "…";
            string keyHash;
            using (var sha = SHA256.Create())
                keyHash = BitConverter.ToString(
                    sha.ComputeHash(Encoding.UTF8.GetBytes(key)))
                    .Replace("-", "").ToLowerInvariant();

            // INSERT ... SELECT kèm điều kiện đếm: giới hạn 10 key đang hoạt
            // động được kiểm tra ngay trong câu lệnh ghi (UPDLOCK/HOLDLOCK
            // để hai yêu cầu tạo cùng lúc không cùng vượt giới hạn),
            // OUTPUT trả Id mới. Không có dòng nào được chèn
            // (Scalar = null) nghĩa là đã đủ 10.
            object newId = DataAccess.Scalar(
                "INSERT INTO ApiKeys(UserId, Name, KeyHash, Prefix) OUTPUT INSERTED.Id " +
                "SELECT @uid, @name, @hash, @prefix " +
                "WHERE (SELECT COUNT(*) FROM ApiKeys WITH (UPDLOCK, HOLDLOCK) " +
                "WHERE UserId=@uid AND IsActive=1) < @max",
                DataAccess.Param("@uid", AuthHelper.CurrentUserId.Value),
                DataAccess.Param("@name", name),
                DataAccess.Param("@hash", keyHash),
                DataAccess.Param("@prefix", prefix),
                DataAccess.Param("@max", MaxActiveKeys));
            if (newId == null || newId == DBNull.Value)
            {
                ShowMsg("Bạn đã có đủ " + MaxActiveKeys +
                    " key đang hoạt động. Hãy thu hồi một key cũ trước khi tạo thêm.", false);
                return;
            }

            // Audit chỉ ghi Id/prefix, tuyệt đối không ghi key gốc hay hash.
            AuditLog.Write("CreateApiKey",
                "Tạo API key Id=" + Convert.ToInt32(newId) + ", Prefix=" + prefix);
            txtName.Text = "";
            Bind();
            // Hiển thị key gốc đúng một lần; panel/label tắt ViewState nên
            // key không bị lưu lại trong trang sau lần hiển thị này.
            pnlNewKey.Visible = true;
            lblNewKey.Text = HttpUtility.HtmlEncode(key);
            ShowMsg("Đã tạo API key. Hãy sao chép key gốc ở khung cảnh báo phía trên.", true);
        }

        protected void gv_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "Revoke") return;
            int id;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out id))
            { ShowMsg("Key không hợp lệ.", false); return; }

            // Điều kiện UserId=@uid (từ session) + IsActive=1: không thu hồi
            // được key của người khác, thu hồi lại key cũ cũng không đổi gì.
            int changed = DataAccess.Execute(
                "UPDATE ApiKeys SET IsActive=0 WHERE Id=@id AND UserId=@uid AND IsActive=1",
                DataAccess.Param("@id", id),
                DataAccess.Param("@uid", AuthHelper.CurrentUserId.Value));
            if (changed == 0)
            {
                ShowMsg("Không tìm thấy key đang hoạt động của bạn để thu hồi.", false);
                Bind();
                return;
            }

            AuditLog.Write("RevokeApiKey", "Thu hồi API key Id=" + id);
            ShowMsg("Đã thu hồi API key.", true);
            Bind();
        }

        private void ShowMsg(string text, bool ok)
        {
            lblMsg.Visible = true;
            lblMsg.CssClass = ok ? "msg-ok" : "msg-error";
            lblMsg.Text = HttpUtility.HtmlEncode(text);
        }
    }
}
