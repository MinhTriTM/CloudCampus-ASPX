using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CloudCampus
{
    public partial class CustomerWallet : Page
    {

        protected void Page_Load(object sender, EventArgs e)
        { AuthHelper.RequireRole(Roles.Customer); if (!IsPostBack) Bind(); }
        private void Bind()
        {
            lblBalance.Text = WalletService.GetBalance(AuthHelper.CurrentUserId.Value).ToString("N0") + " đ";
            gv.DataSource = DataAccess.Query(
                "SELECT TOP 50 * FROM Transactions WHERE UserId=@uid ORDER BY TransactionId DESC",
                DataAccess.Param("@uid", AuthHelper.CurrentUserId.Value));
            gv.DataBind();
        }
        protected void btnDeposit_Click(object sender, EventArgs e)
        {
            decimal amount;
            if (decimal.TryParse(txtAmount.Text, out amount) && amount > 0 && amount <= 10000000)
            {
                WalletService.Deposit(AuthHelper.CurrentUserId.Value, amount, "Nạp tiền mô phỏng");
                AuditLog.Write("Deposit", amount.ToString("N0"));
            }
            Bind();
        }
    }
}
