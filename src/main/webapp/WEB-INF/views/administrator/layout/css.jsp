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
<!-- Nike Official Typography & Shadcn v4 Nova Design System -->
<link rel="stylesheet" href="${env}/css/common/nike-fonts.css?v=vi20261207">
<link rel="stylesheet" href="${env}/css/admin/v2/tokens.css?v=vi20261207">
<link rel="stylesheet" href="${env}/css/admin/v2/components.css?v=vi20261208b">
<link rel="stylesheet" href="${env}/css/admin/v2/shadcn-blocks.css?v=vi20261207">
<link rel="stylesheet" href="${env}/css/admin/v2/print.css?v=vi20261207">
