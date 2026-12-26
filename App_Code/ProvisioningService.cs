using System;
using System.Data;

namespace CloudCampus
{
    /// <summary>
    /// Cấp phát máy mô phỏng: kiểm tra tài nguyên node còn trống trước khi cấp,
    /// tính giá theo giờ/tháng, trừ ví, ghi hóa đơn và log sử dụng.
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

        /// <summary>Tìm node còn đủ CPU/RAM/SSD/GPU cho gói; null nếu hết tài nguyên.</summary>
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

        /// <summary>
        /// Thuê máy: kiểm tra node, áp mã giảm giá, trừ ví, cấp máy, ghi hóa đơn.
        /// Trả thông báo lỗi hoặc null nếu thành công.
        /// </summary>
        public static string RentMachine(int userId, int planId, int months, string osName, string couponCode)
        {
            var plans = DataAccess.Query("SELECT * FROM Plans WHERE PlanId=@id AND IsActive=1",
                DataAccess.Param("@id", planId));
            if (plans.Rows.Count == 0) return "Gói không tồn tại hoặc đã ngừng bán.";
            var plan = plans.Rows[0];

            var nodeId = FindNodeForPlan(plan);
            if (!nodeId.HasValue) return "Hết tài nguyên trống cho gói này, vui lòng chọn gói khác.";

            var discount = WalletService.RedeemCoupon(couponCode, planId);
            var price = PriceFor(plan, months, discount);
            if (!WalletService.TryCharge(userId, price, "Rent",
                    "Thuê gói " + plan["Name"] + " " + months + " tháng"))
                return "Số dư ví không đủ. Cần " + price.ToString("N0") + " đ.";

            var ip = "10.10." + (nodeId.Value % 250 + 1) + "." + (new Random().Next(2, 250));
            var vmId = Convert.ToInt32(DataAccess.Scalar(
                "INSERT INTO VirtualMachines(UserId,PlanId,NodeId,OsName,IpAddress,Status,StartAt,ExpireAt) " +
                "OUTPUT INSERTED.VmId VALUES(@uid,@plan,@node,@os,@ip,'Running',GETDATE(),DATEADD(MONTH,@months,GETDATE()))",
                DataAccess.Param("@uid", userId), DataAccess.Param("@plan", planId),
                DataAccess.Param("@node", nodeId.Value), DataAccess.Param("@os", osName),
                DataAccess.Param("@ip", ip), DataAccess.Param("@months", months)));

            DataAccess.Execute(
                "UPDATE Nodes SET CpuUsed=CpuUsed+@cpu, RamUsedGb=RamUsedGb+@ram, " +
                "SsdUsedGb=SsdUsedGb+@ssd, GpuUsed=GpuUsed+@gpu WHERE NodeId=@node",
                DataAccess.Param("@cpu", Convert.ToInt32(plan["CpuCores"])),
                DataAccess.Param("@ram", Convert.ToInt32(plan["RamGb"])),
                DataAccess.Param("@ssd", Convert.ToInt32(plan["SsdGb"])),
                DataAccess.Param("@gpu", Convert.ToInt32(plan["GpuCount"])),
                DataAccess.Param("@node", nodeId.Value));

            DataAccess.Execute(
                "INSERT INTO Invoices(UserId,VmId,Amount,DiscountPercent,Status) VALUES(@uid,@vm,@amt,@disc,'Paid')",
                DataAccess.Param("@uid", userId), DataAccess.Param("@vm", vmId),
                DataAccess.Param("@amt", price), DataAccess.Param("@disc", discount));
            DataAccess.Execute(
                "INSERT INTO UsageLogs(VmId,CpuPercent,RamPercent,BandwidthMb) VALUES(@vm,5,10,0)",
                DataAccess.Param("@vm", vmId));
            AuditLog.Write("RentMachine", "VmId=" + vmId + " PlanId=" + planId + " Price=" + price);
            return null;
        }

        /// <summary>Gia hạn máy; không đủ tiền thì tạm dừng máy (Suspended).</summary>
        public static string RenewMachine(int userId, int vmId, int months)
        {
            var rows = DataAccess.Query(
                "SELECT vm.*, p.PricePerMonth, p.Name FROM VirtualMachines vm " +
                "JOIN Plans p ON p.PlanId=vm.PlanId WHERE vm.VmId=@vm AND vm.UserId=@uid AND vm.Status<>'Cancelled'",
                DataAccess.Param("@vm", vmId), DataAccess.Param("@uid", userId));
            if (rows.Rows.Count == 0) return "Không tìm thấy máy đang hoạt động của bạn (máy đã hủy không gia hạn được).";
            var price = Convert.ToDecimal(rows.Rows[0]["PricePerMonth"]) * months;
            if (!WalletService.TryCharge(userId, price, "Renew", "Gia hạn máy #" + vmId))
            {
                DataAccess.Execute("UPDATE VirtualMachines SET Status='Suspended' WHERE VmId=@vm",
                    DataAccess.Param("@vm", vmId));
                AuditLog.Write("SuspendMachine", "VmId=" + vmId + " hết số dư khi gia hạn");
                return "Số dư không đủ, máy đã bị tạm dừng. Nạp thêm tiền rồi gia hạn lại.";
            }
            DataAccess.Execute(
                "UPDATE VirtualMachines SET Status='Running', ExpireAt=DATEADD(MONTH,@m,ExpireAt) WHERE VmId=@vm",
                DataAccess.Param("@m", months), DataAccess.Param("@vm", vmId));
            return null;
        }

        /// <summary>Hủy máy: trả tài nguyên về node, hoàn tiền phần chưa dùng theo ngày.</summary>
        public static string CancelMachine(int userId, int vmId)
        {
            var rows = DataAccess.Query(
                "SELECT vm.*, p.CpuCores,p.RamGb,p.SsdGb,p.GpuCount,p.PricePerMonth " +
                "FROM VirtualMachines vm JOIN Plans p ON p.PlanId=vm.PlanId " +
                "WHERE vm.VmId=@vm AND vm.UserId=@uid AND vm.Status<>'Cancelled'",
                DataAccess.Param("@vm", vmId), DataAccess.Param("@uid", userId));
            if (rows.Rows.Count == 0) return "Không tìm thấy máy đang hoạt động của bạn.";
            var r = rows.Rows[0];
            var daysLeft = Math.Max(0, (Convert.ToDateTime(r["ExpireAt"]) - DateTime.Now).Days);
            var refund = Math.Round(Convert.ToDecimal(r["PricePerMonth"]) * daysLeft / 30m, 0);
            DataAccess.Execute("UPDATE VirtualMachines SET Status='Cancelled' WHERE VmId=@vm",
                DataAccess.Param("@vm", vmId));
            DataAccess.Execute(
                "UPDATE Nodes SET CpuUsed=CpuUsed-@cpu, RamUsedGb=RamUsedGb-@ram, " +
                "SsdUsedGb=SsdUsedGb-@ssd, GpuUsed=GpuUsed-@gpu WHERE NodeId=@node",
                DataAccess.Param("@cpu", Convert.ToInt32(r["CpuCores"])),
                DataAccess.Param("@ram", Convert.ToInt32(r["RamGb"])),
                DataAccess.Param("@ssd", Convert.ToInt32(r["SsdGb"])),
                DataAccess.Param("@gpu", Convert.ToInt32(r["GpuCount"])),
                DataAccess.Param("@node", Convert.ToInt32(r["NodeId"])));
            WalletService.Refund(userId, refund, "Hoàn tiền hủy máy #" + vmId + " (" + daysLeft + " ngày còn lại)");
            AuditLog.Write("CancelMachine", "VmId=" + vmId + " Refund=" + refund);
            return null;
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
