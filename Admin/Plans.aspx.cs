using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CloudCampus
{
    public partial class AdminPlans : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            AuthHelper.RequireRole(Roles.Admin);
            if (!IsPostBack)
            {
                var added = Request.QueryString["added"];
                if (!string.IsNullOrWhiteSpace(added))
                    ShowMsg("Đã thêm gói mới: " + added + ".", true);
                Bind();
            }
        }

        private void Bind()
        { gv.DataSource = DataAccess.Query("SELECT * FROM Plans ORDER BY BillingCycle, PricePerMonth, PlanId"); gv.DataBind(); }

        protected string FormatSalePrice(object priceObj, object saleObj, object cycleObj)
        {
            decimal original = Convert.ToDecimal(priceObj);
            int sale = PlanPricing.ClampSale(saleObj);
            string cycle = PlanPricing.NormalizeCycle(cycleObj);
            string suffix = cycle == "Yearly" ? "/năm" : "/tháng";
            decimal finalPrice = PlanPricing.EffectivePrice(original, sale);
            if (sale > 0)
                return "<span style=\"color:var(--primary)\">" + finalPrice.ToString("N0") + " đ" + suffix + "</span> <span class=\"badge running\">-" + sale + "%</span>";
            return finalPrice.ToString("N0") + " đ" + suffix;
        }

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
            return decimal.TryParse(Convert.ToString(value), System.Globalization.NumberStyles.Number, System.Globalization.CultureInfo.InvariantCulture, out result) && result >= 0;
        }

        private static bool TrySalePercent(object value, out int pct)
        {
            return int.TryParse(Convert.ToString(value), out pct) && pct >= 0 && pct <= 90;
        }

        private static bool IsValidCategory(string category)
        {
            return category == "VPS" || category == "GPU" ||
                   category == "Storage" || category == "API";
        }

        protected void btnCancelAll_Click(object sender, EventArgs e)
        {
            Bind();
            ShowMsg("Đã hủy các thay đổi chưa lưu.", true);
        }

        protected void btnSaveAll_Click(object sender, EventArgs e)
        {
            var updates = new System.Collections.Generic.List<Tuple<int, string, decimal, int, bool>>();
            foreach (GridViewRow row in gv.Rows)
            {
                if (row.RowType != DataControlRowType.DataRow) continue;
                int planId = Convert.ToInt32(gv.DataKeys[row.RowIndex].Value);
                var ddlCycle = (DropDownList)row.FindControl("ddlCycle");
                var txtPrice = (TextBox)row.FindControl("txtPrice");
                var txtSale = (TextBox)row.FindControl("txtSale");
                var chkActive = (CheckBox)row.FindControl("chkActive");

                decimal price;
                int sale;
                if (!TryNonNegativeDecimal(txtPrice.Text.Trim(), out price))
                {
                    ShowMsg("Gói #" + planId + ": Giá gốc không hợp lệ.", false);
                    return;
                }
                if (!TrySalePercent(txtSale.Text.Trim(), out sale))
                {
                    ShowMsg("Gói #" + planId + ": Sale (%) phải từ 0 đến 90.", false);
                    return;
                }
                string cycle = PlanPricing.NormalizeCycle(ddlCycle.SelectedValue);
                updates.Add(Tuple.Create(planId, cycle, price, sale, chkActive.Checked));
            }

            using (var conn = DataAccess.CreateConnection())
            {
                conn.Open();
                using (var tx = conn.BeginTransaction())
                {
                    try
                    {
                        foreach (var u in updates)
                        {
                            using (var cmd = new System.Data.SqlClient.SqlCommand(
                                "UPDATE Plans SET BillingCycle=@Cycle, PricePerMonth=@Price, SalePercent=@Sale, IsActive=@Active WHERE PlanId=@id", conn, tx))
                            {
                                cmd.Parameters.AddWithValue("@Cycle", u.Item2);
                                cmd.Parameters.AddWithValue("@Price", u.Item3);
                                cmd.Parameters.AddWithValue("@Sale", u.Item4);
                                cmd.Parameters.AddWithValue("@Active", u.Item5);
                                cmd.Parameters.AddWithValue("@id", u.Item1);
                                cmd.ExecuteNonQuery();
                            }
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
            AuditLog.Write("AdminBulkUpdate", "Plans count=" + updates.Count);
            Bind();
            ShowMsg("Đã lưu thay đổi cho " + updates.Count + " gói dịch vụ (transaction nguyên tử).", true);
        }

        protected void gv_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            int planId = Convert.ToInt32(e.Keys[0]);
            int vmCount = Convert.ToInt32(DataAccess.Scalar(
                "SELECT COUNT(*) FROM VirtualMachines WHERE PlanId=@id",
                DataAccess.Param("@id", planId)));
            if (vmCount > 0)
            {
                ShowMsg("Không thể xóa gói #" + planId + " đang có " + vmCount + " máy ảo tham chiếu. Hãy bỏ tick 'Đang bán' thay thế.", false);
                return;
            }
            DataAccess.Execute("DELETE FROM Plans WHERE PlanId=@id",
                DataAccess.Param("@id", planId));
            AuditLog.Write("AdminDelete", "Plans " + planId);
            ShowMsg("Đã xóa gói #" + planId + ".", true);
            Bind();
        }
    }
}
