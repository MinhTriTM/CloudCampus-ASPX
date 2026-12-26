using System;
using System.Data.SqlClient;

namespace CloudCampus
{
    /// <summary>
    /// Ví nội bộ: nạp tiền mô phỏng, trừ tiền thuê máy, hoàn tiền.
    /// Mọi thay đổi số dư đều ghi Transactions và chạy trong transaction SQL
    /// để tránh trừ tiền hai lần khi người dùng bấm đúp.
    /// </summary>
    public static class WalletService
    {
        public static decimal GetBalance(int userId)
        {
            var v = DataAccess.Scalar("SELECT Balance FROM Wallets WHERE UserId=@uid",
                DataAccess.Param("@uid", userId));
            return v == null || v == DBNull.Value ? 0m : Convert.ToDecimal(v);
        }

        public static void EnsureWallet(int userId)
        {
            DataAccess.Execute(
                "IF NOT EXISTS(SELECT 1 FROM Wallets WHERE UserId=@uid) INSERT INTO Wallets(UserId,Balance) VALUES(@uid,0)",
                DataAccess.Param("@uid", userId));
        }

        /// <summary>Nạp tiền mô phỏng (không cổng thanh toán thật).</summary>
        public static void Deposit(int userId, decimal amount, string note)
        {
            if (amount <= 0) throw new ArgumentException("Số tiền nạp phải dương.");
            ChangeBalance(userId, amount, "Deposit", note);
        }

        /// <summary>Trừ tiền; trả false nếu số dư không đủ, không trừ âm.</summary>
        public static bool TryCharge(int userId, decimal amount, string type, string note)
        {
            if (amount < 0) throw new ArgumentException("Số tiền trừ không được âm.");
            using (var conn = DataAccess.CreateConnection())
            {
                conn.Open();
                using (var tx = conn.BeginTransaction())
                {
                    // Khóa dòng ví trong transaction để tránh race condition.
                    using (var cmd = new SqlCommand(
                        "SELECT Balance FROM Wallets WITH (UPDLOCK) WHERE UserId=@uid", conn, tx))
                    {
                        cmd.Parameters.AddWithValue("@uid", userId);
                        var balance = Convert.ToDecimal(cmd.ExecuteScalar() ?? 0m);
                        if (balance < amount) { tx.Rollback(); return false; }
                    }
                    using (var cmd = new SqlCommand(
                        "UPDATE Wallets SET Balance=Balance-@amt WHERE UserId=@uid;" +
                        "INSERT INTO Transactions(UserId,Type,Amount,Note) VALUES(@uid,@type,-@amt,@note);",
                        conn, tx))
                    {
                        cmd.Parameters.AddWithValue("@uid", userId);
                        cmd.Parameters.AddWithValue("@amt", amount);
                        cmd.Parameters.AddWithValue("@type", type);
                        cmd.Parameters.AddWithValue("@note", note);
                        cmd.ExecuteNonQuery();
                    }
                    tx.Commit();
                    return true;
                }
            }
        }

        public static void Refund(int userId, decimal amount, string note)
        {
            if (amount > 0) ChangeBalance(userId, amount, "Refund", note);
        }

        private static void ChangeBalance(int userId, decimal delta, string type, string note)
        {
            using (var conn = DataAccess.CreateConnection())
            {
                conn.Open();
                using (var tx = conn.BeginTransaction())
                {
                    using (var cmd = new SqlCommand(
                        "UPDATE Wallets SET Balance=Balance+@delta WHERE UserId=@uid;" +
                        "INSERT INTO Transactions(UserId,Type,Amount,Note) VALUES(@uid,@type,@delta,@note);",
                        conn, tx))
                    {
                        cmd.Parameters.AddWithValue("@uid", userId);
                        cmd.Parameters.AddWithValue("@delta", delta);
                        cmd.Parameters.AddWithValue("@type", type);
                        cmd.Parameters.AddWithValue("@note", note);
                        cmd.ExecuteNonQuery();
                    }
                    tx.Commit();
                }
            }
        }

        /// <summary>
        /// Kiểm tra mã giảm giá: còn hạn, còn lượt, đúng gói áp dụng.
        /// Trả phần trăm giảm (0 nếu không hợp lệ) và tăng lượt dùng khi hợp lệ.
        /// </summary>
        public static int RedeemCoupon(string code, int planId)
        {
            if (string.IsNullOrWhiteSpace(code)) return 0;
            var table = DataAccess.Query(
                "SELECT CouponId, DiscountPercent, PlanId FROM Coupons " +
                "WHERE Code=@code AND IsActive=1 AND ExpiresAt>GETDATE() AND UsedCount<MaxUses",
                DataAccess.Param("@code", code.Trim()));
            if (table.Rows.Count == 0) return 0;
            var row = table.Rows[0];
            if (row["PlanId"] != DBNull.Value && Convert.ToInt32(row["PlanId"]) != planId) return 0;
            DataAccess.Execute("UPDATE Coupons SET UsedCount=UsedCount+1 WHERE CouponId=@id",
                DataAccess.Param("@id", Convert.ToInt32(row["CouponId"])));
            return Convert.ToInt32(row["DiscountPercent"]);
        }
    }
}
