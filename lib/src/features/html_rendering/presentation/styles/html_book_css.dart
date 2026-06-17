class HtmlBookCss {
  const HtmlBookCss();

  String build() => '''
@font-face{font-family:Tajawal;src:local("Tajawal");font-weight:400}
:root{--bg:#f6f2e8;--green:#33593f;--text:#272727;--line:#33593f;--paper:#fffaf0;--side:#e9e2d3}
*{box-sizing:border-box}
body{margin:0;background:var(--bg);color:var(--text);font-family:Tajawal,system-ui,sans-serif;line-height:1.75;display:grid;grid-template-columns:300px 1fr;direction:rtl}
.sidebar{position:sticky;top:0;height:100vh;overflow:auto;background:var(--side);border-left:1px solid rgba(51,89,63,.25);padding:22px}
.brand{display:block;color:var(--green);font-weight:800;text-decoration:none;margin-bottom:18px}.download{display:block;background:var(--green);color:white;text-decoration:none;text-align:center;border-radius:10px;padding:10px;margin:12px 0}
.toc{padding-right:20px}.toc a{color:var(--text);text-decoration:none}.toc ol{padding-right:18px;font-size:.92rem}
main{padding:40px}.cover-page,.book-page{min-height:calc(100vh - 80px);background-color:var(--bg);background-size:cover;background-position:center;border-radius:24px;box-shadow:0 20px 60px rgba(0,0,0,.08);padding:44px}.cover-card,.page-inner,.toc-card{background:rgba(246,242,232,.92);border-radius:20px;padding:34px;max-width:920px;margin:auto}.cover-card{text-align:center;margin-top:18vh}
h1{font-size:4.2rem;line-height:1.1;color:var(--green);text-align:center;background:#e3eadf;border-radius:24px;padding:30px}h2{font-size:1.35rem;color:var(--green);border-bottom:2px solid var(--green);padding-bottom:8px;margin-top:32px}h3{font-size:1.18rem;color:var(--green);margin-top:24px}p,li{font-size:1.06rem}.callout,blockquote{background:#ede6d8;border:1px solid var(--green);border-radius:14px;padding:14px 18px;margin:18px 0}.callout strong{color:var(--green)}figure{text-align:center}img{max-width:100%;border-radius:18px}.page-break{break-after:page;border-top:2px dashed rgba(51,89,63,.35);margin:30px 0}
.nav-next-prev{display:flex;justify-content:space-between;gap:12px;margin-top:32px}.nav-next-prev a{color:var(--green);text-decoration:none;font-weight:700}
@media(max-width:900px){body{display:block}.sidebar{position:relative;height:auto}.cover-page,.book-page{border-radius:0}main{padding:0}}
''';
}
