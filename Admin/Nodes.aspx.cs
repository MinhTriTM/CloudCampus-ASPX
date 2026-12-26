using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CloudCampus
{
    public partial class AdminNodes : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        { AuthHelper.RequireRole(Roles.Admin); if (!IsPostBack) Bind(); }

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

        protected void btnAdd_Click(object sender, EventArgs e)
        {
            int cpu, ram, ssd, gpu;
            var name = txtName.Text.Trim();
            if (name.Length == 0 ||
                !TryNonNegativeInt(txtCpuTotal.Text, out cpu) ||
                !TryNonNegativeInt(txtRamTotalGb.Text, out ram) ||
                !TryNonNegativeInt(txtSsdTotalGb.Text, out ssd) ||
                !TryNonNegativeInt(txtGpuTotal.Text, out gpu))
            { ShowMsg("Dữ liệu node không hợp lệ: cần tên và các tổng tài nguyên không âm.", false); return; }

            var location = txtLocation.Text.Trim();
            DataAccess.Execute("INSERT INTO Nodes(Name,Location,CpuTotal,RamTotalGb,SsdTotalGb,GpuTotal) VALUES(@Name,@Location,@CpuTotal,@RamTotalGb,@SsdTotalGb,@GpuTotal)",
                DataAccess.Param("@Name", name),
                DataAccess.Param("@Location", location.Length == 0 ? (object)DBNull.Value : location),
                DataAccess.Param("@CpuTotal", cpu), DataAccess.Param("@RamTotalGb", ram),
                DataAccess.Param("@SsdTotalGb", ssd), DataAccess.Param("@GpuTotal", gpu));
            AuditLog.Write("AdminAdd", "Nodes " + name);
            ShowMsg("Đã thêm node " + name + ".", true);
            Bind();
        }

        protected void gv_RowEditing(object sender, GridViewEditEventArgs e)
        { gv.EditIndex = e.NewEditIndex; Bind(); }

        protected void gv_RowCancelingEdit(object sender, GridViewCancelEditEventArgs e)
        { gv.EditIndex = -1; Bind(); }

        protected void gv_RowUpdating(object sender, GridViewUpdateEventArgs e)
        {
            int cpu, ram, ssd, gpu;
            var name = Convert.ToString(e.NewValues["Name"]).Trim();
            var location = Convert.ToString(e.NewValues["Location"]).Trim();
            var isActive = e.NewValues["IsActive"] != null && Convert.ToBoolean(e.NewValues["IsActive"]);
            if (name.Length == 0 ||
                !TryNonNegativeInt(e.NewValues["CpuTotal"], out cpu) ||
                !TryNonNegativeInt(e.NewValues["RamTotalGb"], out ram) ||
                !TryNonNegativeInt(e.NewValues["SsdTotalGb"], out ssd) ||
                !TryNonNegativeInt(e.NewValues["GpuTotal"], out gpu))
            {
                ShowMsg("Dữ liệu node không hợp lệ: cần tên và các tổng tài nguyên không âm.", false);
                e.Cancel = true;
                return;
            }

            var nodeId = Convert.ToInt32(e.Keys[0]);
            var current = DataAccess.Query(
                "SELECT CpuUsed, RamUsedGb, SsdUsedGb, GpuUsed FROM Nodes WHERE NodeId=@id",
                DataAccess.Param("@id", nodeId));
            if (current.Rows.Count == 0)
            { ShowMsg("Node không còn tồn tại.", false); e.Cancel = true; return; }
            var used = current.Rows[0];
            if (cpu < Convert.ToInt32(used["CpuUsed"]) || ram < Convert.ToInt32(used["RamUsedGb"]) ||
                ssd < Convert.ToInt32(used["SsdUsedGb"]) || gpu < Convert.ToInt32(used["GpuUsed"]))
            {
                ShowMsg("Tổng tài nguyên không được nhỏ hơn phần đang dùng trên node.", false);
                e.Cancel = true;
                return;
            }

            DataAccess.Execute(
                "UPDATE Nodes SET Name=@Name, Location=@Location, CpuTotal=@CpuTotal, RamTotalGb=@RamTotalGb, " +
                "SsdTotalGb=@SsdTotalGb, GpuTotal=@GpuTotal, IsActive=@IsActive WHERE NodeId=@id",
                DataAccess.Param("@Name", name),
                DataAccess.Param("@Location", location.Length == 0 ? (object)DBNull.Value : location),
                DataAccess.Param("@CpuTotal", cpu), DataAccess.Param("@RamTotalGb", ram),
                DataAccess.Param("@SsdTotalGb", ssd), DataAccess.Param("@GpuTotal", gpu),
                DataAccess.Param("@IsActive", isActive), DataAccess.Param("@id", nodeId));
            AuditLog.Write("AdminUpdate", "Nodes " + nodeId);
            gv.EditIndex = -1;
            ShowMsg("Đã cập nhật node #" + nodeId + ".", true);
            Bind();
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
