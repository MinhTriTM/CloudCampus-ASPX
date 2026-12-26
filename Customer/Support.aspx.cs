using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CloudCampus
{
    public partial class CustomerSupport : Page
    {

        protected void Page_Load(object sender, EventArgs e)
        { AuthHelper.RequireRole(Roles.Customer); if (!IsPostBack) Bind(); }
        private void Bind()
        {
            gv.DataSource = DataAccess.Query(
                "SELECT * FROM SupportTickets WHERE UserId=@uid ORDER BY TicketId DESC",
                DataAccess.Param("@uid", AuthHelper.CurrentUserId.Value));
            gv.DataBind();
        }
        protected void btnSend_Click(object sender, EventArgs e)
        {
            // Kiểm tra file upload: whitelist đuôi + giới hạn dung lượng, đổi tên ngẫu nhiên.
            if (fuImage.HasFile)
            {
                var ext = System.IO.Path.GetExtension(fuImage.FileName).ToLowerInvariant();
                if (ext != ".jpg" && ext != ".jpeg" && ext != ".png")
                { lblMsg.Visible = true; lblMsg.CssClass = "msg-error";
                  lblMsg.Text = "Chỉ nhận ảnh jpg/png."; return; }
                if (fuImage.PostedFile.ContentLength > 2 * 1024 * 1024)
                { lblMsg.Visible = true; lblMsg.CssClass = "msg-error";
                  lblMsg.Text = "Ảnh tối đa 2MB."; return; }
                var dir = Server.MapPath("~/Uploads");
                System.IO.Directory.CreateDirectory(dir);
                fuImage.SaveAs(System.IO.Path.Combine(dir, Guid.NewGuid().ToString("N") + ext));
            }
            DataAccess.Execute(
                "INSERT INTO SupportTickets(UserId,Title,Content) VALUES(@uid,@t,@c)",
                DataAccess.Param("@uid", AuthHelper.CurrentUserId.Value),
                DataAccess.Param("@t", txtTitle.Text.Trim()),
                DataAccess.Param("@c", txtContent.Text.Trim()));
            AuditLog.Write("CreateTicket", txtTitle.Text.Trim());
            Bind();
        }
    }
}
