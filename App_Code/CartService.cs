using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace CloudCampus
{
    [Serializable]
    public class CartItem
    {
        public string ItemId { get; set; }
        public int PlanId { get; set; }
        public string PlanName { get; set; }
        public string Category { get; set; }
        public string BillingCycle { get; set; }
        public int SalePercent { get; set; }
        public int Months { get; set; }
        public decimal PricePerMonth { get; set; }
        public string CouponCode { get; set; }
        public string OsName { get; set; }
        public DateTime AddedAt { get; set; }

        public decimal EstimatedSubtotal
        {
            // Ước tính đã gồm giảm kỳ dài như khi trừ ví (#21); coupon
            // kiểm chứng và áp ở server lúc checkout nên chưa trừ ở đây.
            get { return PlanPricing.TermTotal(PricePerMonth, BillingCycle, Months); }
        }
    }

    /// <summary>
    /// Quản lý giỏ hàng thuê dịch vụ lưu theo Session (không cần thay đổi schema DB).
    /// Giá thực tế và coupon luôn được kiểm chứng lại ở server khi thanh toán
    /// qua ProvisioningService.RentMachine.
    /// </summary>
    public static class CartService
    {
        private const string SessionKey = "CC_CART_ITEMS";

        public static List<CartItem> GetItems()
        {
            var ctx = HttpContext.Current;
            if (ctx == null || ctx.Session == null) return new List<CartItem>();
            var list = ctx.Session[SessionKey] as List<CartItem>;
            if (list == null)
            {
                list = new List<CartItem>();
                ctx.Session[SessionKey] = list;
            }
            return list;
        }

        public static int Count
        {
            get { return GetItems().Count; }
        }

        public static void Add(CartItem item)
        {
            if (item == null) return;
            var list = GetItems();
            var normCoupon = (item.CouponCode ?? "").Trim().ToUpperInvariant();
            var normOs = string.IsNullOrWhiteSpace(item.OsName) ? "Ubuntu 22.04" : item.OsName.Trim();

            var existing = list.FirstOrDefault(x =>
                x.PlanId == item.PlanId &&
                string.Equals((x.CouponCode ?? "").Trim(), normCoupon, StringComparison.OrdinalIgnoreCase) &&
                string.Equals(x.OsName ?? "", normOs, StringComparison.OrdinalIgnoreCase));

            if (existing != null)
            {
                existing.Months = Math.Min(12, existing.Months + item.Months);
                existing.AddedAt = DateTime.Now;
                return;
            }

            item.ItemId = Guid.NewGuid().ToString("N");
            item.CouponCode = normCoupon;
            item.OsName = normOs;
            item.AddedAt = DateTime.Now;
            if (item.Months < 1 || item.Months > 12) item.Months = 1;
            list.Add(item);
        }

        public static void Remove(string itemId)
        {
            var list = GetItems();
            list.RemoveAll(x => x.ItemId == itemId);
        }

        public static void Clear()
        {
            GetItems().Clear();
        }
    }
}
