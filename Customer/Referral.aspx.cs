using System;
using System.Data;
using System.Web;
using System.Web.UI;

namespace CloudCampus
{
    /// <summary>
    /// Giới thiệu bạn bè: mã suy ra từ UserId (ReferralCode), link đăng ký
    /// kèm ?ref=MÃ. Thống kê đọc từ Users.ReferredByUserId; email người
    /// được giới thiệu được che một phần để tôn trọng riêng tư.
    /// Thưởng chỉ là con số mô phỏng, không cộng vào ví ở bản demo.
    /// </summary>
    public partial class CustomerReferral : Page
    {
        // Thưởng mô phỏng mỗi người: đọc từ cài đặt hệ thống
        // (Admin/SystemSettings.aspx), mặc định 20.000 đ khi DB cũ
        // chưa có bảng Settings. Kẹp 0-10.000.000 cho an toàn hiển thị.
        private static decimal SimulatedRewardPerPerson
        {
            get
            {
                var value = SystemSettings.GetDecimal(SystemSettings.ReferralReward, 20000m);
                return Math.Max(0m, Math.Min(10000000m, value));
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            AuthHelper.RequireRole(Roles.Customer);
            if (!IsPostBack) Bind();
        }

        private void Bind()
        {
            var userId = AuthHelper.CurrentUserId.Value;
            var code = ReferralCode.ForUser(userId);
            lblCode.Text = HttpUtility.HtmlEncode(code);

            // Link tuyệt đối theo địa chỉ trang hiện tại (không hard-code domain).
            var origin = Request.Url.GetLeftPart(UriPartial.Authority);
            txtLink.Text = origin + ResolveUrl("~/Account/Register.aspx") +
                           "?ref=" + HttpUtility.UrlEncode(code);

            DataTable referred;
            try
            {
                referred = DataAccess.Query(
                    "SELECT FullName, Email, CreatedAt FROM Users " +
                    "WHERE ReferredByUserId=@uid ORDER BY CreatedAt DESC, UserId DESC",
                    DataAccess.Param("@uid", userId));
            }
            catch (Exception)
            {
                // Database cũ chưa có cột ReferredByUserId: báo rõ cách nâng cấp
                // thay vì sập trang (xem migration trong README).
                lblMsg.Visible = true;
                lblMsg.CssClass = "msg-error";
                lblMsg.Text = "Chưa tải được thống kê giới thiệu. Nếu database tạo từ bản cũ, " +
                              "hãy chạy migration thêm cột Users.ReferredByUserId trong README.";
                referred = new DataTable();
            }

            var view = new DataTable();
            view.Columns.Add("FullName", typeof(string));
            view.Columns.Add("EmailMasked", typeof(string));
            view.Columns.Add("CreatedAt", typeof(DateTime));
            foreach (DataRow r in referred.Rows)
            {
                view.Rows.Add(Convert.ToString(r["FullName"]),
                              MaskEmail(Convert.ToString(r["Email"])),
                              Convert.ToDateTime(r["CreatedAt"]));
            }

            lblCount.Text = view.Rows.Count.ToString();
            lblReward.Text = (view.Rows.Count * SimulatedRewardPerPerson).ToString("N0");
            gv.DataSource = view;
            gv.DataBind();
        }

        /// <summary>Che email: giữ ký tự đầu và tên miền, ví dụ a***@gmail.com.</summary>
        private static string MaskEmail(string email)
        {
            if (string.IsNullOrEmpty(email)) return "";
            var at = email.IndexOf('@');
            if (at <= 0) return "***";
            return email.Substring(0, 1) + "***" + email.Substring(at);
        }
    }
}
