<%@ Page Title="Đăng ký" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Register.aspx.cs" Inherits="CloudCampus.Register" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Đăng ký - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="vc-auth-wrap">
    <div class="vc-auth-glow g1" aria-hidden="true"></div>
    <div class="vc-auth-glow g2" aria-hidden="true"></div>

    <div class="vc-auth-box">
        <!-- Logo căn giữa đồng bộ với Login.aspx -->
        <div class="vc-auth-brand">
            <span class="logo-mark vc-auth-logo-mark" aria-hidden="true">
                <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M17.5 19H9a7 7 0 1 1 6.71-9h1.79a4.5 4.5 0 1 1 0 9Z"/>
                </svg>
            </span>
            <div class="vc-auth-brand-text">
                <div class="b-top">CLOUD</div>
                <div class="b-bot">CAMPUS<span>_</span></div>
            </div>
        </div>

        <!-- Underline tabs Đăng ký / Đăng nhập -->
        <div class="vc-auth-tabs" role="tablist">
            <a href="Register.aspx" class="vc-auth-tab active" aria-current="page">Đăng ký</a>
            <a href="Login.aspx" class="vc-auth-tab">Đăng nhập</a>
        </div>

        <asp:Label ID="lblError" runat="server" CssClass="msg-error" Visible="false" />
        <asp:Label ID="lblRef" runat="server" CssClass="msg-info" Visible="false" />

        <div class="vc-auth-fields">
            <div class="vc-input-icon">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>
                <asp:TextBox ID="txtName" runat="server" placeholder="Họ và tên" />
            </div>
            <div class="vc-input-icon">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="2" y="4" width="20" height="16" rx="2"/><path d="m22 7-8.97 5.7a1.94 1.94 0 0 1-2.06 0L2 7"/></svg>
                <asp:TextBox ID="txtEmail" runat="server" TextMode="Email" placeholder="Email" />
            </div>
            <div class="vc-input-icon">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="11" width="18" height="11" rx="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/></svg>
                <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" placeholder="Mật khẩu (tối thiểu 8 ký tự)" />
            </div>
            <asp:Button ID="btnRegister" runat="server" Text="Tạo tài khoản" CssClass="btn btn-block" OnClick="btnRegister_Click" />
        </div>

        <p class="vc-auth-foot">
            Đã có tài khoản? <a href="Login.aspx">Đăng nhập ngay</a>
        </p>
    </div>
</div>
</asp:Content>
