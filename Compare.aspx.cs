using System;
using System.Web.UI;

namespace CloudCampus
{
    public partial class Compare : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) Bind();
        }

        protected void ddlCategory_SelectedIndexChanged(object sender, EventArgs e)
        {
            Bind();
        }

        private void Bind()
        {
            try
            {
                string category = ddlCategory.SelectedValue;
                // Whitelist loại gói; giá trị lọc vẫn truyền qua SqlParameter.
                if (category != "VPS" && category != "GPU" &&
                    category != "Storage" && category != "API") category = "";
                gv.DataSource = category.Length == 0
                    ? DataAccess.Query(
                        "SELECT * FROM Plans WHERE IsActive=1 ORDER BY Category, PricePerMonth")
                    : DataAccess.Query(
                        "SELECT * FROM Plans WHERE IsActive=1 AND Category=@cat " +
                        "ORDER BY PricePerMonth",
                        DataAccess.Param("@cat", category));
                gv.DataBind();
                lblMsg.Visible = false;
            }
            catch (Exception)
            {
                // CSDL chưa sẵn sàng: trang công khai vẫn mở, chỉ báo chưa tải được.
                lblMsg.Text = "Chưa tải được bảng so sánh. Hãy chạy script Database/CloudCampus.sql rồi tải lại trang.";
                lblMsg.Visible = true;
            }
        }
    }
}
