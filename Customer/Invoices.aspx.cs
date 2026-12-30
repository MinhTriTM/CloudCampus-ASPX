using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CloudCampus
{
    public partial class CustomerInvoices : Page
    {

        protected string FormatOrderCode(object idObj, object createdObj)
        {
            int id = idObj == null || idObj == DBNull.Value ? 0 : Convert.ToInt32(idObj);
            DateTime dt = createdObj == null || createdObj == DBNull.Value ? DateTime.Now : Convert.ToDateTime(createdObj);
            return string.Format("DH-{0:yyyyMMdd}-{1:D6}", dt, id);
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            AuthHelper.RequireRole(Roles.Customer);
            gv.DataSource = DataAccess.Query(
                "SELECT * FROM Invoices WHERE UserId=@uid ORDER BY InvoiceId DESC",
                DataAccess.Param("@uid", AuthHelper.CurrentUserId.Value));
            gv.DataBind();
        }
    }
}
