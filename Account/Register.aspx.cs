using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CloudCampus
{
    public partial class Register : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;
            // Link giới thiệu ?ref=CC-000123-45: chỉ báo khi mã hợp lệ và
            // người giới thiệu tồn tại; mã sai thì im lặng bỏ qua.
            if (ResolveReferrerId().HasValue)
            {
                lblRef.Text = "Bạn được một thành viên CloudCampus giới thiệu. " +
                              "Đăng ký xong, hệ thống sẽ ghi nhận cho người giới thiệu.";
                lblRef.Visible = true;
            }
        }

        /// <summary>
        /// Giải mã ?ref= và kiểm tra người giới thiệu tồn tại, đang hoạt động.
        /// Trả null nếu không có mã, mã sai số kiểm tra, hoặc tài khoản không
        /// còn hoạt động — đăng ký vẫn diễn ra bình thường, chỉ không ghi nhận.
        /// </summary>
        private int? ResolveReferrerId()
        {
            int referrerId;
            if (!ReferralCode.TryParseUserId(Request.QueryString["ref"], out referrerId))
                return null;
            try
            {
                var count = DataAccess.Scalar(
                    "SELECT COUNT(*) FROM Users WHERE UserId=@id AND IsActive=1",
                    DataAccess.Param("@id", referrerId));
                return Convert.ToInt32(count) > 0 ? (int?)referrerId : null;
            }
            catch
            {
                // Database chưa sẵn sàng: không chặn trang đăng ký vì mã giới thiệu.
                return null;
            }
        }

        protected void btnRegister_Click(object sender, EventArgs e)
        {
            if (txtPassword.Text.Length < 8)
            { lblError.Text = "Mật khẩu tối thiểu 8 ký tự."; lblError.Visible = true; return; }
            var exists = DataAccess.Scalar("SELECT COUNT(*) FROM Users WHERE Email=@e",
                DataAccess.Param("@e", txtEmail.Text.Trim()));
            if (Convert.ToInt32(exists) > 0)
            { lblError.Text = "Email đã được đăng ký."; lblError.Visible = true; return; }
            // Kiểm tra lại người giới thiệu ở server lúc ghi (không tin query string).
            var referrerId = ResolveReferrerId();
            var userId = Convert.ToInt32(DataAccess.Scalar(
                "INSERT INTO Users(RoleId,FullName,Email,PasswordHash,ReferredByUserId) " +
                "OUTPUT INSERTED.UserId " +
                "VALUES((SELECT RoleId FROM Roles WHERE Name='Customer'),@name,@email,@hash,@ref)",
                DataAccess.Param("@name", txtName.Text.Trim()),
                DataAccess.Param("@email", txtEmail.Text.Trim()),
                DataAccess.Param("@hash", PasswordHasher.Hash(txtPassword.Text)),
                DataAccess.Param("@ref", (object)referrerId ?? DBNull.Value)));
            WalletService.EnsureWallet(userId);
            AuthHelper.SignIn(userId, txtName.Text.Trim(), Roles.Customer);
            AuditLog.Write("Register", txtEmail.Text.Trim() +
                (referrerId.HasValue ? "; ReferredBy=" + referrerId.Value : ""));
            Response.Redirect("~/Customer/Plans.aspx");
        }
    }
}
