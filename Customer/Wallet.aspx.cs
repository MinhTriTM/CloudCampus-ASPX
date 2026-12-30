using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CloudCampus
{
    public partial class CustomerWallet : Page
    {

        protected void Page_Load(object sender, EventArgs e)
        { AuthHelper.RequireRole(Roles.Customer); if (!IsPostBack) { RequestToken.Get(ViewState); /* seed token ở GET: bấm đúp dùng chung token */ Bind(); } }
        protected string FormatTxCode(object idObj, object createdObj)
        {
            int id = idObj == null || idObj == DBNull.Value ? 0 : Convert.ToInt32(idObj);
            DateTime dt = createdObj == null || createdObj == DBNull.Value ? DateTime.Now : Convert.ToDateTime(createdObj);
            return string.Format("GD-{0:yyyyMMdd}-{1:D6}", dt, id);
        }

        private void Bind()
        {
            lblBalance.Text = WalletService.GetBalance(AuthHelper.CurrentUserId.Value).ToString("N0") + " đ";
            gv.DataSource = DataAccess.Query(
                "SELECT TOP 50 * FROM Transactions WHERE UserId=@uid ORDER BY TransactionId DESC",
                DataAccess.Param("@uid", AuthHelper.CurrentUserId.Value));
            gv.DataBind();
        }
        // Nạp nhanh mệnh giá sẵn (mô phỏng); whitelist số tiền ở server.
        protected void btnDenom_Command(object sender, CommandEventArgs e)
        {
            AuthHelper.RequireRole(Roles.Customer);
            decimal amount;
            var allowed = new decimal[] { 50000, 100000, 200000, 500000, 1000000 };
            if (decimal.TryParse(Convert.ToString(e.CommandArgument), out amount)
                && Array.IndexOf(allowed, amount) >= 0)
            {
                var error = WalletService.Deposit(AuthHelper.CurrentUserId.Value, amount,
                    "Nạp tiền mô phỏng mệnh giá " + amount.ToString("N0") + " đ",
                    RequestToken.Get(ViewState));
                if (error == null || RequestToken.IsDuplicateMessage(error))
                    RequestToken.Rotate(ViewState);
                if (error == null) AuditLog.Write("Deposit", amount.ToString("N0"));
                lblMsg.Visible = error != null;
                lblMsg.CssClass = "msg-error";
                lblMsg.Text = error;
            }
            Bind();
        }
        protected void btnDeposit_Click(object sender, EventArgs e)
        {
            decimal amount;
            if (decimal.TryParse(txtAmount.Text, out amount) && amount > 0 && amount <= 10000000)
            {
                var error = WalletService.Deposit(AuthHelper.CurrentUserId.Value, amount,
                    "Nạp tiền mô phỏng", RequestToken.Get(ViewState));
                if (error == null || RequestToken.IsDuplicateMessage(error))
                    RequestToken.Rotate(ViewState);
                if (error == null) AuditLog.Write("Deposit", amount.ToString("N0"));
                lblMsg.Visible = error != null;
                lblMsg.CssClass = "msg-error";
                lblMsg.Text = error;
            }
            Bind();
        }
    }
}
