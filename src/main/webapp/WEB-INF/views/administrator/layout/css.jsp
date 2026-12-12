<link rel="icon" href="${env}/images/admin/nike-favicon.ico">
<!-- Instant FOUC-free Theme & Sidebar State Hydrator -->
<script>
(function () {
    try {
        var savedTheme = localStorage.getItem('av2-theme');
        var prefersDark = window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches;
        var theme = savedTheme || (prefersDark ? 'dark' : 'light');
        document.documentElement.setAttribute('data-theme', theme);
        var savedSidebar = localStorage.getItem('av2-sidebar');
        if (window.innerWidth >= 1024 && (savedSidebar === 'collapsed' || savedSidebar === 'expanded')) {
            document.documentElement.setAttribute('data-sidebar', savedSidebar);
        }
    } catch (e) {}
})();
</script>
<!-- Critical Font Preloads (Eliminates FOUT / reload font jump) -->
<link rel="preload" href="${env}/fonts/space-grotesk-latin.woff2" as="font" type="font/woff2" crossorigin>
<link rel="preload" href="${env}/fonts/space-grotesk-vietnamese.woff2" as="font" type="font/woff2" crossorigin>
<link rel="preload" href="${env}/fonts/be-vietnam-pro-latin-400.woff2" as="font" type="font/woff2" crossorigin>
<link rel="preload" href="${env}/fonts/be-vietnam-pro-vietnamese-400.woff2" as="font" type="font/woff2" crossorigin>
<link rel="preload" href="${env}/fonts/be-vietnam-pro-latin-500.woff2" as="font" type="font/woff2" crossorigin>
<link rel="preload" href="${env}/fonts/be-vietnam-pro-vietnamese-500.woff2" as="font" type="font/woff2" crossorigin>
<link rel="preload" href="${env}/fonts/jetbrains-mono-latin.woff2" as="font" type="font/woff2" crossorigin>
<link rel="preload" href="${env}/fonts/jetbrains-mono-vietnamese.woff2" as="font" type="font/woff2" crossorigin>
<!-- Nike Direct Admin Typography & Design System -->
<link rel="stylesheet" href="${env}/css/common/nike-fonts.css?v=20261212c">
<link rel="stylesheet" href="${env}/css/admin/v2/tokens.css?v=20261212c">
<link rel="stylesheet" href="${env}/css/admin/v2/components.css?v=20261212c">
<link rel="stylesheet" href="${env}/css/admin/v2/shadcn-blocks.css?v=20261212c">
<link rel="stylesheet" href="${env}/css/admin/v2/print.css?v=20261212c">
