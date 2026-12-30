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
                updates.Add(Tuple.Create(nodeId, name, location, cpu, ram, ssd, gpu, Tuple.Create(active)));
            }

            foreach (var u in updates)
            {
                DataAccess.Execute(
                    "UPDATE Nodes SET Name=@Name, Location=@Location, CpuTotal=@CpuTotal, RamTotalGb=@RamTotalGb, " +
                    "SsdTotalGb=@SsdTotalGb, GpuTotal=@GpuTotal, IsActive=@IsActive WHERE NodeId=@id",
                    DataAccess.Param("@Name", u.Item2),
                    DataAccess.Param("@Location", u.Item3.Length == 0 ? (object)DBNull.Value : u.Item3),
                    DataAccess.Param("@CpuTotal", u.Item4),
                    DataAccess.Param("@RamTotalGb", u.Item5),
                    DataAccess.Param("@SsdTotalGb", u.Item6),
                    DataAccess.Param("@GpuTotal", u.Item7),
                    DataAccess.Param("@IsActive", u.Rest.Item1),
                    DataAccess.Param("@id", u.Item1));
            }
            AuditLog.Write("AdminBulkUpdate", "Nodes count=" + updates.Count);
            Bind();
            ShowMsg("Đã lưu thay đổi cho " + updates.Count + " node.", true);
        }

        protected void gv_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            DataAccess.Execute("DELETE FROM Nodes WHERE NodeId=@id",
                DataAccess.Param("@id", Convert.ToInt32(e.Keys[0])));
            AuditLog.Write("AdminDelete", "Nodes " + e.Keys[0]);
            Bind();
        }
    }
}
