using System;
using System.Data;
using System.Data.SqlClient;

namespace CloudCampus
{
    /// <summary>
    /// Cấp phát máy mô phỏng: kiểm tra tài nguyên node còn trống trước khi cấp,
    /// tính giá theo giờ/tháng, trừ ví, ghi hóa đơn và log sử dụng.
    /// Thuê/gia hạn/hủy đều chạy trong MỘT SqlTransaction (khóa dòng ví, node,
    /// máy, coupon) nên bấm đúp/request đồng thời không trừ tiền hai lần,
    /// không cấp vượt tài nguyên node, không hoàn tiền hai lần.
    /// Hết số dư khi gia hạn thì máy chuyển trạng thái Suspended.
    /// </summary>
    public static class ProvisioningService
    {
        public static decimal PriceFor(DataRow plan, int months, int discountPercent)
        {
            var monthly = Convert.ToDecimal(plan["PricePerMonth"]);
            var total = monthly * months;
            return Math.Round(total * (100 - discountPercent) / 100m, 0);
        }

        public static decimal HourlyPrice(DataRow plan)
        {
            return Convert.ToDecimal(plan["PricePerHour"]);
        }

        /// <summary>Tìm node còn đủ CPU/RAM/SSD/GPU cho gói; null nếu hết tài nguyên.
        /// Chỉ để hiển thị/kiểm tra nhanh — cấp máy thật khóa lại trong transaction.</summary>
        public static int? FindNodeForPlan(DataRow plan)
        {
            var v = DataAccess.Scalar(
                "SELECT TOP 1 NodeId FROM Nodes WHERE IsActive=1 " +
                "AND CpuTotal-CpuUsed>=@cpu AND RamTotalGb-RamUsedGb>=@ram " +
                "AND SsdTotalGb-SsdUsedGb>=@ssd AND GpuTotal-GpuUsed>=@gpu ORDER BY NodeId",
                DataAccess.Param("@cpu", Convert.ToInt32(plan["CpuCores"])),
                DataAccess.Param("@ram", Convert.ToInt32(plan["RamGb"])),
                DataAccess.Param("@ssd", Convert.ToInt32(plan["SsdGb"])),
                DataAccess.Param("@gpu", Convert.ToInt32(plan["GpuCount"])));
            return v == null || v == DBNull.Value ? (int?)null : Convert.ToInt32(v);
        }

        private static int Exec(SqlConnection conn, SqlTransaction tx, string sql,
            params SqlParameter[] parameters)
        {
            using (var cmd = new SqlCommand(sql, conn, tx))
            {
                cmd.Parameters.AddRange(parameters);
                return cmd.ExecuteNonQuery();
            }
        }

        private static object ScalarTx(SqlConnection conn, SqlTransaction tx, string sql,
            params SqlParameter[] parameters)
        {
            using (var cmd = new SqlCommand(sql, conn, tx))
            {
                cmd.Parameters.AddRange(parameters);
                return cmd.ExecuteScalar();
            }
        }

        private static void AuditTx(SqlConnection conn, SqlTransaction tx, int userId,
            string action, string detail)
        {
            Exec(conn, tx,
                "INSERT INTO AuditLogs(UserId, Action, Detail) VALUES(@uid,@action,@detail)",
                DataAccess.Param("@uid", userId),
                DataAccess.Param("@action", action),
                DataAccess.Param("@detail",
                    detail.Length <= 500 ? detail : detail.Substring(0, 500)));
        }

        /// <summary>
        /// Thuê máy nguyên tử: khóa gói + ví + node, kiểm tra số dư và tài
        /// nguyên TRƯỚC khi tiêu lượt coupon, rồi trừ ví/cấp máy/ghi hóa đơn
        /// trong cùng transaction. Bản cũ tiêu coupon trước khi trừ tiền
        /// (thiếu số dư vẫn mất lượt) và trừ tiền xong mới cấp máy ở kết nối
        /// khác (lỗi giữa chừng là mất tiền không có máy, hai request đồng
        /// thời cấp vượt tài nguyên node).
        /// Trả thông báo lỗi hoặc null nếu thành công.
        /// </summary>
        public static string RentMachine(int userId, int planId, int months, string osName, string couponCode)
        {
            if (months <= 0) return "Số tháng thuê không hợp lệ.";
            WalletService.EnsureWallet(userId);
            using (var conn = DataAccess.CreateConnection())
            {
                conn.Open();
                using (var tx = conn.BeginTransaction())
                {
                    try
                    {
                        string planName = null;
                        int cpu = 0, ram = 0, ssd = 0, gpu = 0;
                        decimal monthly = 0m;
                        using (var cmd = new SqlCommand(
                            "SELECT Name, CpuCores, RamGb, SsdGb, GpuCount, PricePerMonth " +
                            "FROM Plans WITH (UPDLOCK) WHERE PlanId=@plan AND IsActive=1", conn, tx))
                        {
                            cmd.Parameters.AddWithValue("@plan", planId);
                            using (var reader = cmd.ExecuteReader())
                            {
                                if (reader.Read())
                                {
                                    planName = Convert.ToString(reader["Name"]);
                                    cpu = Convert.ToInt32(reader["CpuCores"]);
                                    ram = Convert.ToInt32(reader["RamGb"]);
                                    ssd = Convert.ToInt32(reader["SsdGb"]);
                                    gpu = Convert.ToInt32(reader["GpuCount"]);
                                    monthly = Convert.ToDecimal(reader["PricePerMonth"]);
                                }
                            }
                        }
                        if (planName == null)
                        { tx.Rollback(); return "Gói không tồn tại hoặc đã ngừng bán."; }

                        // Xem trước % giảm để tính giá/kiểm tra số dư; lượt coupon
                        // chỉ bị tiêu ở câu UPDATE nguyên tử phía dưới, sau khi
                        // đã chắc chắn đủ tiền và còn node.
                        var discount = 0;
                        if (!string.IsNullOrWhiteSpace(couponCode))
                        {
                            var d = ScalarTx(conn, tx,
                                "SELECT DiscountPercent FROM Coupons WITH (UPDLOCK) " +
                                "WHERE Code=@code AND IsActive=1 AND ExpiresAt>GETDATE() " +
                                "AND UsedCount<MaxUses AND (PlanId IS NULL OR PlanId=@plan)",
                                DataAccess.Param("@code", couponCode.Trim()),
                                DataAccess.Param("@plan", planId));
                            if (d != null && d != DBNull.Value) discount = Convert.ToInt32(d);
                        }
                        var price = Math.Round(monthly * months * (100 - discount) / 100m, 0);

                        var balanceValue = ScalarTx(conn, tx,
                            "SELECT Balance FROM Wallets WITH (UPDLOCK) WHERE UserId=@uid",
                            DataAccess.Param("@uid", userId));
                        var balance = balanceValue == null || balanceValue == DBNull.Value
                            ? 0m : Convert.ToDecimal(balanceValue);
                        if (balance < price)
                        {
                            tx.Rollback();
                            return "Số dư ví không đủ. Cần " + price.ToString("N0") + " đ.";
                        }

                        var nodeValue = ScalarTx(conn, tx,
                            "SELECT TOP 1 NodeId FROM Nodes WITH (UPDLOCK) WHERE IsActive=1 " +
                            "AND CpuTotal-CpuUsed>=@cpu AND RamTotalGb-RamUsedGb>=@ram " +
                            "AND SsdTotalGb-SsdUsedGb>=@ssd AND GpuTotal-GpuUsed>=@gpu ORDER BY NodeId",
                            DataAccess.Param("@cpu", cpu), DataAccess.Param("@ram", ram),
                            DataAccess.Param("@ssd", ssd), DataAccess.Param("@gpu", gpu));
                        if (nodeValue == null || nodeValue == DBNull.Value)
                        {
                            tx.Rollback();
                            return "Hết tài nguyên trống cho gói này, vui lòng chọn gói khác.";
                        }
                        var nodeId = Convert.ToInt32(nodeValue);

                        if (discount > 0)
                        {
                            var used = Exec(conn, tx,
                                "UPDATE Coupons SET UsedCount=UsedCount+1 " +
                                "WHERE Code=@code AND IsActive=1 AND ExpiresAt>GETDATE() " +
                                "AND UsedCount<MaxUses AND (PlanId IS NULL OR PlanId=@plan)",
                                DataAccess.Param("@code", couponCode.Trim()),
                                DataAccess.Param("@plan", planId));
                            if (used != 1)
                            {
                                tx.Rollback();
                                return "Mã giảm giá vừa hết lượt, vui lòng thử lại.";
                            }
                        }

                        var charged = Exec(conn, tx,
                            "UPDATE Wallets SET Balance=Balance-@price " +
                            "WHERE UserId=@uid AND Balance>=@price",
                            DataAccess.Param("@price", price),
                            DataAccess.Param("@uid", userId));
                        if (charged != 1)
                        {
                            tx.Rollback();
                            return "Số dư ví không đủ. Cần " + price.ToString("N0") + " đ.";
                        }
                        Exec(conn, tx,
                            "INSERT INTO Transactions(UserId,Type,Amount,Note) VALUES(@uid,'Rent',-@price,@note)",
                            DataAccess.Param("@uid", userId),
                            DataAccess.Param("@price", price),
                            DataAccess.Param("@note", "Thuê gói " + planName + " " + months + " tháng"));

                        var ip = "10.10." + (nodeId % 250 + 1) + "." + (new Random().Next(2, 250));
                        var vmId = Convert.ToInt32(ScalarTx(conn, tx,
                            "INSERT INTO VirtualMachines(UserId,PlanId,NodeId,OsName,IpAddress,Status,StartAt,ExpireAt) " +
                            "OUTPUT INSERTED.VmId VALUES(@uid,@plan,@node,@os,@ip,'Running',GETDATE(),DATEADD(MONTH,@months,GETDATE()))",
                            DataAccess.Param("@uid", userId), DataAccess.Param("@plan", planId),
                            DataAccess.Param("@node", nodeId), DataAccess.Param("@os", osName),
                            DataAccess.Param("@ip", ip), DataAccess.Param("@months", months)));

                        Exec(conn, tx,
                            "UPDATE Nodes SET CpuUsed=CpuUsed+@cpu, RamUsedGb=RamUsedGb+@ram, " +
                            "SsdUsedGb=SsdUsedGb+@ssd, GpuUsed=GpuUsed+@gpu WHERE NodeId=@node",
                            DataAccess.Param("@cpu", cpu), DataAccess.Param("@ram", ram),
                            DataAccess.Param("@ssd", ssd), DataAccess.Param("@gpu", gpu),
                            DataAccess.Param("@node", nodeId));
                        Exec(conn, tx,
                            "INSERT INTO Invoices(UserId,VmId,Amount,DiscountPercent,Status) VALUES(@uid,@vm,@amt,@disc,'Paid')",
                            DataAccess.Param("@uid", userId), DataAccess.Param("@vm", vmId),
                            DataAccess.Param("@amt", price), DataAccess.Param("@disc", discount));
                        Exec(conn, tx,
                            "INSERT INTO UsageLogs(VmId,CpuPercent,RamPercent,BandwidthMb) VALUES(@vm,5,10,0)",
                            DataAccess.Param("@vm", vmId));
                        AuditTx(conn, tx, userId, "RentMachine",
                            "VmId=" + vmId + " PlanId=" + planId + " Price=" + price);
                        tx.Commit();
                        return null;
                    }
                    catch
                    {
                        try { tx.Rollback(); } catch { }
                        throw;
                    }
                }
            }
        }

        /// <summary>Gia hạn máy nguyên tử; không đủ tiền thì tạm dừng máy
        /// (Suspended) và không trừ đồng nào. Hạn mới tính từ max(hạn cũ,
        /// hôm nay) — bản cũ cộng từ hạn cũ nên máy đã hết hạn lâu gia hạn
        /// xong vẫn hết hạn. Ghi hóa đơn để doanh thu đối chiếu được.</summary>
        public static string RenewMachine(int userId, int vmId, int months)
        {
            if (months <= 0) return "Số tháng gia hạn không hợp lệ.";
            WalletService.EnsureWallet(userId);
            using (var conn = DataAccess.CreateConnection())
            {
                conn.Open();
                using (var tx = conn.BeginTransaction())
                {
                    try
                    {
                        decimal price;
                        using (var cmd = new SqlCommand(
                            "SELECT p.PricePerMonth FROM VirtualMachines vm WITH (UPDLOCK) " +
                            "JOIN Plans p ON p.PlanId=vm.PlanId " +
                            "WHERE vm.VmId=@vm AND vm.UserId=@uid AND vm.Status<>'Cancelled'",
                            conn, tx))
                        {
                            cmd.Parameters.AddWithValue("@vm", vmId);
                            cmd.Parameters.AddWithValue("@uid", userId);
                            var v = cmd.ExecuteScalar();
                            if (v == null || v == DBNull.Value)
                            {
                                tx.Rollback();
                                return "Không tìm thấy máy đang hoạt động của bạn (máy đã hủy không gia hạn được).";
                            }
                            price = Convert.ToDecimal(v) * months;
                        }

                        var charged = Exec(conn, tx,
                            "UPDATE Wallets SET Balance=Balance-@price " +
                            "WHERE UserId=@uid AND Balance>=@price",
                            DataAccess.Param("@price", price),
                            DataAccess.Param("@uid", userId));
                        if (charged != 1)
                        {
                            Exec(conn, tx,
                                "UPDATE VirtualMachines SET Status='Suspended' " +
                                "WHERE VmId=@vm AND UserId=@uid AND Status<>'Cancelled'",
                                DataAccess.Param("@vm", vmId),
                                DataAccess.Param("@uid", userId));
                            AuditTx(conn, tx, userId, "SuspendMachine",
                                "VmId=" + vmId + " hết số dư khi gia hạn");
                            tx.Commit();
                            return "Số dư không đủ, máy đã bị tạm dừng. Nạp thêm tiền rồi gia hạn lại.";
                        }

                        Exec(conn, tx,
                            "INSERT INTO Transactions(UserId,Type,Amount,Note) VALUES(@uid,'Renew',-@price,@note)",
                            DataAccess.Param("@uid", userId),
                            DataAccess.Param("@price", price),
                            DataAccess.Param("@note", "Gia hạn máy #" + vmId + " " + months + " tháng"));
                        Exec(conn, tx,
                            "UPDATE VirtualMachines SET Status='Running', " +
                            "ExpireAt=DATEADD(MONTH,@m, CASE WHEN ExpireAt>GETDATE() THEN ExpireAt ELSE GETDATE() END) " +
                            "WHERE VmId=@vm AND UserId=@uid AND Status<>'Cancelled'",
                            DataAccess.Param("@m", months),
                            DataAccess.Param("@vm", vmId),
                            DataAccess.Param("@uid", userId));
                        Exec(conn, tx,
                            "INSERT INTO Invoices(UserId,VmId,Amount,DiscountPercent,Status) VALUES(@uid,@vm,@amt,0,'Paid')",
                            DataAccess.Param("@uid", userId), DataAccess.Param("@vm", vmId),
                            DataAccess.Param("@amt", price));
                        AuditTx(conn, tx, userId, "RenewMachine",
                            "VmId=" + vmId + " Months=" + months + " Price=" + price);
                        tx.Commit();
                        return null;
                    }
                    catch
                    {
                        try { tx.Rollback(); } catch { }
                        throw;
                    }
                }
            }
        }

        /// <summary>
        /// Hủy máy nguyên tử: câu UPDATE trạng thái có điều kiện
        /// Status&lt;&gt;'Cancelled' là cổng duy nhất — request thứ hai (bấm đúp/
        /// đồng thời) trúng 0 dòng nên không hoàn tiền/trả tài nguyên lần nữa.
        /// Hoàn tiền theo tỉ lệ thời gian còn lại của hóa đơn đã trả gần nhất
        /// và không vượt số đã trả; bản cũ hoàn theo giá tháng của gói nên
        /// máy Docker GPU thuê theo giờ hủy sớm được hoàn cả tháng.
        /// </summary>
        public static string CancelMachine(int userId, int vmId)
        {
            WalletService.EnsureWallet(userId);
            using (var conn = DataAccess.CreateConnection())
            {
                conn.Open();
                using (var tx = conn.BeginTransaction())
                {
                    try
                    {
                        int nodeId, cpu, ram, ssd, gpu;
                        DateTime startAt, expireAt;
                        decimal monthly;
                        using (var cmd = new SqlCommand(
                            "SELECT vm.NodeId, vm.StartAt, vm.ExpireAt, " +
                            "p.CpuCores, p.RamGb, p.SsdGb, p.GpuCount, p.PricePerMonth " +
                            "FROM VirtualMachines vm WITH (UPDLOCK) " +
                            "JOIN Plans p ON p.PlanId=vm.PlanId " +
                            "WHERE vm.VmId=@vm AND vm.UserId=@uid AND vm.Status<>'Cancelled'",
                            conn, tx))
                        {
                            cmd.Parameters.AddWithValue("@vm", vmId);
                            cmd.Parameters.AddWithValue("@uid", userId);
                            using (var reader = cmd.ExecuteReader())
                            {
                                if (!reader.Read())
                                {
                                    tx.Rollback();
                                    return "Không tìm thấy máy đang hoạt động của bạn.";
                                }
                                nodeId = Convert.ToInt32(reader["NodeId"]);
                                startAt = Convert.ToDateTime(reader["StartAt"]);
                                expireAt = Convert.ToDateTime(reader["ExpireAt"]);
                                cpu = Convert.ToInt32(reader["CpuCores"]);
                                ram = Convert.ToInt32(reader["RamGb"]);
                                ssd = Convert.ToInt32(reader["SsdGb"]);
                                gpu = Convert.ToInt32(reader["GpuCount"]);
                                monthly = Convert.ToDecimal(reader["PricePerMonth"]);
                            }
                        }

                        var cancelled = Exec(conn, tx,
                            "UPDATE VirtualMachines SET Status='Cancelled' " +
                            "WHERE VmId=@vm AND UserId=@uid AND Status<>'Cancelled'",
                            DataAccess.Param("@vm", vmId),
                            DataAccess.Param("@uid", userId));
                        if (cancelled != 1)
                        {
                            tx.Rollback();
                            return "Máy đã được hủy trước đó.";
                        }

                        // Trả tài nguyên, sàn 0 để số liệu lệch cũ không âm thêm.
                        Exec(conn, tx,
                            "UPDATE Nodes SET " +
                            "CpuUsed=CASE WHEN CpuUsed>=@cpu THEN CpuUsed-@cpu ELSE 0 END, " +
                            "RamUsedGb=CASE WHEN RamUsedGb>=@ram THEN RamUsedGb-@ram ELSE 0 END, " +
                            "SsdUsedGb=CASE WHEN SsdUsedGb>=@ssd THEN SsdUsedGb-@ssd ELSE 0 END, " +
                            "GpuUsed=CASE WHEN GpuUsed>=@gpu THEN GpuUsed-@gpu ELSE 0 END " +
                            "WHERE NodeId=@node",
                            DataAccess.Param("@cpu", cpu), DataAccess.Param("@ram", ram),
                            DataAccess.Param("@ssd", ssd), DataAccess.Param("@gpu", gpu),
                            DataAccess.Param("@node", nodeId));

                        var now = DateTime.Now;
                        var totalDays = Math.Max(1.0, (expireAt - startAt).TotalDays);
                        var daysLeft = Math.Max(0.0, (expireAt - now).TotalDays);
                        // Kỳ đã trả gần nhất: từ lúc hóa đơn được tạo tới hạn
                        // máy, để gia hạn không bị chia loãng theo tuổi máy.
                        decimal paid = 0m;
                        var paidAt = startAt;
                        using (var cmd = new SqlCommand(
                            "SELECT TOP 1 Amount, CreatedAt FROM Invoices WITH (UPDLOCK) " +
                            "WHERE VmId=@vm AND UserId=@uid AND Status='Paid' " +
                            "ORDER BY InvoiceId DESC", conn, tx))
                        {
                            cmd.Parameters.AddWithValue("@vm", vmId);
                            cmd.Parameters.AddWithValue("@uid", userId);
                            using (var reader = cmd.ExecuteReader())
                            {
                                if (reader.Read())
                                {
                                    paid = Convert.ToDecimal(reader["Amount"]);
                                    paidAt = Convert.ToDateTime(reader["CreatedAt"]);
                                }
                            }
                        }
                        totalDays = Math.Max(1.0, (expireAt - paidAt).TotalDays);
                        decimal refund;
                        if (paid > 0)
                        {
                            refund = Math.Round(paid * (decimal)(daysLeft / totalDays), 0);
                            if (refund > paid) refund = paid;
                        }
                        else
                        {
                            // Máy cũ chưa có hóa đơn: hoàn theo giá tháng, trần
                            // một tháng để không hoàn quá số đã trả.
                            refund = Math.Round(monthly * (decimal)Math.Min(daysLeft, 30.0) / 30m, 0);
                        }
                        if (refund < 0) refund = 0;

                        if (refund > 0)
                        {
                            Exec(conn, tx,
                                "UPDATE Wallets SET Balance=Balance+@refund WHERE UserId=@uid",
                                DataAccess.Param("@refund", refund),
                                DataAccess.Param("@uid", userId));
                            Exec(conn, tx,
                                "INSERT INTO Transactions(UserId,Type,Amount,Note) VALUES(@uid,'Refund',@refund,@note)",
                                DataAccess.Param("@uid", userId),
                                DataAccess.Param("@refund", refund),
                                DataAccess.Param("@note",
                                    "Hoàn tiền hủy máy #" + vmId + " (" +
                                    Math.Floor(daysLeft) + " ngày còn lại)"));
                        }
                        AuditTx(conn, tx, userId, "CancelMachine",
                            "VmId=" + vmId + " Refund=" + refund);
                        tx.Commit();
                        return null;
                    }
                    catch
                    {
                        try { tx.Rollback(); } catch { }
                        throw;
                    }
                }
            }
        }

        public static void SetStatus(int userId, int vmId, string status)
        {
            if (status != "Running" && status != "Stopped") return;
            DataAccess.Execute(
                "UPDATE VirtualMachines SET Status=@s WHERE VmId=@vm AND UserId=@uid AND Status<>'Cancelled'",
                DataAccess.Param("@s", status), DataAccess.Param("@vm", vmId),
                DataAccess.Param("@uid", userId));
            AuditLog.Write("VmStatus", "VmId=" + vmId + " -> " + status);
        }
    }
}
