using System;
using System.Web.UI;

namespace CloudCampus
{
    /// <summary>
    /// Token chống gửi trùng cho một form postback: token nằm trong ViewState,
    /// nên bấm đúp/F5 gửi lại cùng token; server lưu token ở
    /// Transactions.IdempotencyKey (unique theo UserId) và từ chối lần hai.
    /// Sau khi xử lý thành công (hoặc phát hiện trùng) phải Rotate để lần
    /// thao tác chủ đích tiếp theo dùng token mới.
    /// </summary>
    public static class RequestToken
    {
        private const string ViewStateKey = "CloudCampusRequestToken";

        public static string Get(StateBag viewState)
        {
            var token = viewState[ViewStateKey] as string;
            if (string.IsNullOrEmpty(token))
            {
                token = Guid.NewGuid().ToString("N");
                viewState[ViewStateKey] = token;
            }
            return token;
        }

        public static void Rotate(StateBag viewState)
        {
            viewState[ViewStateKey] = Guid.NewGuid().ToString("N");
        }

        public static bool IsDuplicateMessage(string error)
        {
            return error != null &&
                   error.IndexOf("đã được xử lý", StringComparison.Ordinal) >= 0;
        }
    }
}
