using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CloudCampus
{
    public partial class AdminNodes : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            AuthHelper.RequireRole(Roles.Admin);
            if (!IsPostBack)
            {
                var added = Request.QueryString["added"];
                if (!string.IsNullOrWhiteSpace(added))
                    ShowMsg("Đã thêm node mới: " + added + ".", true);
                Bind();
            }
        }

        private void Bind()
        { gv.DataSource = DataAccess.Query("SELECT * FROM Nodes ORDER BY NodeId"); gv.DataBind(); }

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

        protected void btnCancelAll_Click(object sender, EventArgs e)
        {
            Bind();
            ShowMsg("Đã hủy các thay đổi chưa lưu.", true);
        }

        protected void btnSaveAll_Click(object sender, EventArgs e)
        {
            var updates = new System.Collections.Generic.List<Tuple<int, string, string, int, int, int, int, Tuple<bool>>>();
            foreach (GridViewRow row in gv.Rows)
            {
                if (row.RowType != DataControlRowType.DataRow) continue;
                int nodeId = Convert.ToInt32(gv.DataKeys[row.RowIndex].Value);
                var name = ((TextBox)row.FindControl("txtName")).Text.Trim();
                var location = ((TextBox)row.FindControl("txtLocation")).Text.Trim();
                int cpu, ram, ssd, gpu;
                if (name.Length == 0 ||
                    !TryNonNegativeInt(((TextBox)row.FindControl("txtCpuTotal")).Text.Trim(), out cpu) ||
                    !TryNonNegativeInt(((TextBox)row.FindControl("txtRamTotal")).Text.Trim(), out ram) ||
                    !TryNonNegativeInt(((TextBox)row.FindControl("txtSsdTotal")).Text.Trim(), out ssd) ||
                    !TryNonNegativeInt(((TextBox)row.FindControl("txtGpuTotal")).Text.Trim(), out gpu))
                {
                    ShowMsg("Node #" + nodeId + ": tên không được rỗng và các tổng tài nguyên phải không âm.", false);
                    return;
                }

                var current = DataAccess.Query(
                    "SELECT CpuUsed, RamUsedGb, SsdUsedGb, GpuUsed FROM Nodes WHERE NodeId=@id",
                    DataAccess.Param("@id", nodeId));
                if (current.Rows.Count == 0)
                {
                    ShowMsg("Node #" + nodeId + " không còn tồn tại.", false);
                    return;
                }
                var used = current.Rows[0];
                if (cpu < Convert.ToInt32(used["CpuUsed"]) || ram < Convert.ToInt32(used["RamUsedGb"]) ||
                    ssd < Convert.ToInt32(used["SsdUsedGb"]) || gpu < Convert.ToInt32(used["GpuUsed"]))
                {
                    ShowMsg("Node #" + nodeId + ": tổng tài nguyên không được nhỏ hơn phần đang dùng.", false);
                    return;
                }

                bool active = ((CheckBox)row.FindControl("chkActive")).Checked;
                updates.Add(Tuple.Create(nodeId, name, location, cpu, ram, ssd, gpu, active));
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
                            using (var cmdCheck = new System.Data.SqlClient.SqlCommand(
                                "SELECT CpuUsed, RamUsedGb, SsdUsedGb, GpuUsed FROM Nodes WITH (UPDLOCK) WHERE NodeId=@id", conn, tx))
                            {
                                cmdCheck.Parameters.AddWithValue("@id", u.Item1);
                                using (var reader = cmdCheck.ExecuteReader())
                                {
                                    if (!reader.Read())
                                    {
                                        tx.Rollback();
                                        ShowMsg("Node #" + u.Item1 + " không còn tồn tại.", false);
                                        return;
                                    }
                                    if (u.Item4 < Convert.ToInt32(reader["CpuUsed"]) ||
                                        u.Item5 < Convert.ToInt32(reader["RamUsedGb"]) ||
                                        u.Item6 < Convert.ToInt32(reader["SsdUsedGb"]) ||
                                        u.Item7 < Convert.ToInt32(reader["GpuUsed"]))
                                    {
                                        tx.Rollback();
                                        ShowMsg("Node #" + u.Item1 + ": tổng tài nguyên không được nhỏ hơn phần đang dùng.", false);
                                        return;
                                    }
                                }
                            }
                            using (var cmdUpd = new System.Data.SqlClient.SqlCommand(
                                "UPDATE Nodes SET Name=@Name, Location=@Location, CpuTotal=@CpuTotal, RamTotalGb=@RamTotalGb, " +
                                "SsdTotalGb=@SsdTotalGb, GpuTotal=@GpuTotal, IsActive=@IsActive WHERE NodeId=@id", conn, tx))
                            {
                                cmdUpd.Parameters.AddWithValue("@Name", u.Item2);
                                cmdUpd.Parameters.AddWithValue("@Location", u.Item3.Length == 0 ? (object)DBNull.Value : u.Item3);
                                cmdUpd.Parameters.AddWithValue("@CpuTotal", u.Item4);
                                cmdUpd.Parameters.AddWithValue("@RamTotalGb", u.Item5);
                                cmdUpd.Parameters.AddWithValue("@SsdTotalGb", u.Item6);
                                cmdUpd.Parameters.AddWithValue("@GpuTotal", u.Item7);
                                cmdUpd.Parameters.AddWithValue("@IsActive", u.Rest.Item1);
                                cmdUpd.Parameters.AddWithValue("@id", u.Item1);
                                cmdUpd.ExecuteNonQuery();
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
            AuditLog.Write("AdminBulkUpdate", "Nodes count=" + updates.Count);
            Bind();
            ShowMsg("Đã lưu thay đổi cho " + updates.Count + " node (transaction nguyên tử).", true);
        }

        protected void gv_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            int nodeId = Convert.ToInt32(e.Keys[0]);
            int vmCount = Convert.ToInt32(DataAccess.Scalar(
                "SELECT COUNT(*) FROM VirtualMachines WHERE NodeId=@id",
                DataAccess.Param("@id", nodeId)));
            if (vmCount > 0)
            {
                ShowMsg("Không thể xóa Node #" + nodeId + " đang có " + vmCount + " máy ảo tham chiếu. Hãy bỏ tick 'Hoạt động' thay thế.", false);
                return;
            }
            DataAccess.Execute("DELETE FROM Nodes WHERE NodeId=@id",
                DataAccess.Param("@id", nodeId));
            AuditLog.Write("AdminDelete", "Nodes " + nodeId);
            ShowMsg("Đã xóa Node #" + nodeId + ".", true);
            Bind();
        }
    }
}
