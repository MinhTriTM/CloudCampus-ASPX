using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CloudCampus
{
    public partial class AdminPlans : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        { AuthHelper.RequireRole(Roles.Admin); if (!IsPostBack) Bind(); }

        private void Bind()
        { gv.DataSource = DataAccess.Query("SELECT * FROM Plans ORDER BY PlanId"); gv.DataBind(); }

        private void ShowMsg(string text, bool ok)
        {
            lblMsg.Visible = true;
            lblMsg.CssClass = ok ? "msg-ok" : "msg-error";
            lblMsg.Text = HttpUtility.HtmlEncode(text);
        }

        private static bool TryNonNegativeInt(object value, out int result)
        {
            return int.TryParse(Convert.ToString(value), out result) && result >= 0;
        }

        private static bool TryNonNegativeDecimal(object value, out decimal result)
        {
            return decimal.TryParse(Convert.ToString(value), out result) && result >= 0;
        }

        private static bool IsValidCategory(string category)
        {
            return category == "VPS" || category == "GPU" ||
                   category == "Storage" || category == "API";
        }

        protected void btnAdd_Click(object sender, EventArgs e)
        {
            int cpu, ram, ssd, gpu; decimal priceHour, priceMonth;
            var name = txtName.Text.Trim();
            var category = txtCategory.Text.Trim();
            if (name.Length == 0 || !IsValidCategory(category) ||
                !TryNonNegativeInt(txtCpuCores.Text, out cpu) ||
                !TryNonNegativeInt(txtRamGb.Text, out ram) ||
                !TryNonNegativeInt(txtSsdGb.Text, out ssd) ||
                !TryNonNegativeInt(txtGpuCount.Text, out gpu) ||
                !TryNonNegativeDecimal(txtPricePerHour.Text, out priceHour) ||
                !TryNonNegativeDecimal(txtPricePerMonth.Text, out priceMonth))
            { ShowMsg("Dữ liệu gói không hợp lệ: kiểm tra tên, Category (VPS/GPU/Storage/API) và các số không âm.", false); return; }

            DataAccess.Execute("INSERT INTO Plans(Name,Category,CpuCores,RamGb,SsdGb,GpuCount,PricePerHour,PricePerMonth) VALUES(@Name,@Category,@CpuCores,@RamGb,@SsdGb,@GpuCount,@PricePerHour,@PricePerMonth)",
                DataAccess.Param("@Name", name), DataAccess.Param("@Category", category),
                DataAccess.Param("@CpuCores", cpu), DataAccess.Param("@RamGb", ram),
                DataAccess.Param("@SsdGb", ssd), DataAccess.Param("@GpuCount", gpu),
                DataAccess.Param("@PricePerHour", priceHour), DataAccess.Param("@PricePerMonth", priceMonth));
            AuditLog.Write("AdminAdd", "Plans " + name);
            ShowMsg("Đã thêm gói " + name + ".", true);
            Bind();
        }

        protected void gv_RowEditing(object sender, GridViewEditEventArgs e)
        { gv.EditIndex = e.NewEditIndex; Bind(); }

        protected void gv_RowCancelingEdit(object sender, GridViewCancelEditEventArgs e)
        { gv.EditIndex = -1; Bind(); }

        protected void gv_RowUpdating(object sender, GridViewUpdateEventArgs e)
        {
            int cpu, ram, ssd, gpu; decimal priceHour, priceMonth;
            var name = Convert.ToString(e.NewValues["Name"]).Trim();
            var category = Convert.ToString(e.NewValues["Category"]).Trim();
            var description = Convert.ToString(e.NewValues["Description"]).Trim();
            var isActive = e.NewValues["IsActive"] != null && Convert.ToBoolean(e.NewValues["IsActive"]);
            if (name.Length == 0 || !IsValidCategory(category) ||
                !TryNonNegativeInt(e.NewValues["CpuCores"], out cpu) ||
                !TryNonNegativeInt(e.NewValues["RamGb"], out ram) ||
                !TryNonNegativeInt(e.NewValues["SsdGb"], out ssd) ||
                !TryNonNegativeInt(e.NewValues["GpuCount"], out gpu) ||
                !TryNonNegativeDecimal(e.NewValues["PricePerHour"], out priceHour) ||
                !TryNonNegativeDecimal(e.NewValues["PricePerMonth"], out priceMonth))
            {
                // Giữ nguyên chế độ sửa để admin sửa lại, không ghi dữ liệu sai vào DB.
                ShowMsg("Dữ liệu gói không hợp lệ: kiểm tra tên, Category (VPS/GPU/Storage/API) và các số không âm.", false);
                e.Cancel = true;
                return;
            }

            var planId = Convert.ToInt32(e.Keys[0]);
            DataAccess.Execute(
                "UPDATE Plans SET Name=@Name, Category=@Category, CpuCores=@CpuCores, RamGb=@RamGb, " +
                "SsdGb=@SsdGb, GpuCount=@GpuCount, PricePerHour=@PricePerHour, PricePerMonth=@PricePerMonth, " +
                "Description=@Description, IsActive=@IsActive WHERE PlanId=@id",
                DataAccess.Param("@Name", name), DataAccess.Param("@Category", category),
                DataAccess.Param("@CpuCores", cpu), DataAccess.Param("@RamGb", ram),
                DataAccess.Param("@SsdGb", ssd), DataAccess.Param("@GpuCount", gpu),
                DataAccess.Param("@PricePerHour", priceHour), DataAccess.Param("@PricePerMonth", priceMonth),
                DataAccess.Param("@Description", description.Length == 0 ? (object)DBNull.Value : description),
                DataAccess.Param("@IsActive", isActive), DataAccess.Param("@id", planId));
            AuditLog.Write("AdminUpdate", "Plans " + planId);
            gv.EditIndex = -1;
            ShowMsg("Đã cập nhật gói #" + planId + ".", true);
            Bind();
        }

        protected void gv_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            DataAccess.Execute("DELETE FROM Plans WHERE PlanId=@id",
                DataAccess.Param("@id", Convert.ToInt32(e.Keys[0])));
            AuditLog.Write("AdminDelete", "Plans " + e.Keys[0]);
            Bind();
        }
    }
}
