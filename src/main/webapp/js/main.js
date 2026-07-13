/**
 * TeaLife v2.0 - 前端交互引擎
 */
(function () {
    'use strict';

    // ===== Toast =====
    window.showToast = function (msg, duration) {
        duration = duration || 2200;
        var toast = document.createElement('div');
        toast.className = 'toast';
        toast.textContent = msg;
        document.body.appendChild(toast);
        requestAnimationFrame(function () { toast.classList.add('show'); });
        setTimeout(function () {
            toast.classList.remove('show');
            setTimeout(function () { toast.remove(); }, 300);
        }, duration);
    };

    // ===== 数量步进器 =====
    function initSteppers() {
        document.querySelectorAll('.qty-stepper').forEach(function (s) {
            var input = s.querySelector('input');
            var minus = s.querySelector('.qty-minus');
            var plus  = s.querySelector('.qty-plus');
            if (!input) return;
            if (minus) minus.addEventListener('click', function () {
                var v = parseInt(input.value) || 1;
                if (v > 1) { input.value = v - 1; fireChange(input); }
            });
            if (plus) plus.addEventListener('click', function () {
                var v = parseInt(input.value) || 1;
                if (v < 99) { input.value = v + 1; fireChange(input); }
            });
        });
    }
    function fireChange(el) {
        el.dispatchEvent(new Event('change', { bubbles: true }));
    }

    // ===== Banner 轮播 =====
    function initBanner() {
        var slides = document.querySelectorAll('.banner-slide');
        var dotsContainer = document.querySelector('.banner-dots');
        if (slides.length < 2 || !dotsContainer) return;

        // 预设所有 slide 的 transition
        slides.forEach(function (s) {
            s.style.transition = 'opacity .6s ease';
            s.style.position = 'absolute';
            s.style.top = '0';
            s.style.left = '0';
            s.style.right = '0';
            s.style.bottom = '0';
            s.style.display = 'flex';
            s.style.flexDirection = 'column';
            s.style.alignItems = 'center';
            s.style.justifyContent = 'center';
            s.style.opacity = '0';
            s.style.pointerEvents = 'none';
        });

        var current = 0;
        var timer = null;
        var DURATION = 4500;

        function show(idx) {
            slides.forEach(function (s, i) {
                s.style.opacity = '0';
                s.style.pointerEvents = 'none';
            });
            slides[idx].style.opacity = '1';
            slides[idx].style.pointerEvents = 'auto';
            // dots
            dotsContainer.querySelectorAll('.banner-dot').forEach(function (d, i) {
                d.classList.toggle('active', i === idx);
            });
        }

        // build dots
        dotsContainer.innerHTML = '';
        slides.forEach(function (_, i) {
            var dot = document.createElement('span');
            dot.className = 'banner-dot' + (i === 0 ? ' active' : '');
            dot.addEventListener('click', function () {
                current = i;
                show(i);
                resetTimer();
            });
            dotsContainer.appendChild(dot);
        });

        function next() { current = (current + 1) % slides.length; show(current); }
        function resetTimer() { clearInterval(timer); timer = setInterval(next, DURATION); }

        show(0);
        resetTimer();
    }

    // ===== 滚动动画 =====
    function initScrollReveal() {
        if ('IntersectionObserver' in window) {
            var observer = new IntersectionObserver(function (entries) {
                entries.forEach(function (e) {
                    if (e.isIntersecting) {
                        e.target.classList.add('anim-fade-up');
                        observer.unobserve(e.target);
                    }
                });
            }, { threshold: 0.1 });
            document.querySelectorAll('.drink-card, .rec-card, .tag-card, .stat-card').forEach(function (el) {
                observer.observe(el);
            });
        }
    }

    // ===== 数字跳动动画（仪表盘用） =====
    window.animateCount = function (el, target, duration) {
        var start = 0;
        var startTime = null;
        duration = duration || 1000;
        function step(timestamp) {
            if (!startTime) startTime = timestamp;
            var progress = Math.min((timestamp - startTime) / duration, 1);
            var eased = 1 - Math.pow(1 - progress, 3); // easeOutCubic
            el.textContent = Math.floor(eased * target);
            if (progress < 1) requestAnimationFrame(step);
        }
        requestAnimationFrame(step);
    };

    // ===== 加入购物车 =====
    function initCartForms() {
        document.querySelectorAll('.add-cart-form').forEach(function (form) {
            form.addEventListener('submit', function () {
                var btn = form.querySelector('button[type="submit"]');
                if (btn && !btn.dataset.animating) {
                    btn.dataset.animating = '1';
                    var origText = btn.textContent;
                    btn.textContent = '✓ 已加入购物车';
                    btn.style.background = '#2e7d32';
                    btn.style.transform = 'scale(1.03)';
                    setTimeout(function () {
                        btn.textContent = origText;
                        btn.style.background = '';
                        btn.style.transform = '';
                        btn.dataset.animating = '';
                    }, 2200);
                }
                showToast('✅ 已加入购物车！');
            });
        });
    }

    // ===== 删除确认 =====
    function initConfirms() {
        document.querySelectorAll('[data-confirm]').forEach(function (el) {
            el.addEventListener('click', function (e) {
                if (!confirm(el.getAttribute('data-confirm'))) e.preventDefault();
            });
        });
    }

    // ===== 表单验证 =====
    function initValidation() {
        document.querySelectorAll('.auth-form').forEach(function (f) {
            f.addEventListener('submit', function (e) {
                var u = f.querySelector('[name="username"]');
                var p = f.querySelector('[name="password"]');
                if (u && !u.value.trim()) { e.preventDefault(); showToast('请输入用户名', 2500); return; }
                if (p && !p.value.trim()) { e.preventDefault(); showToast('请输入密码', 2500); return; }
            });
        });
    }

    // ===== Navbar 滚动阴影 =====
    function initNavShadow() {
        var navbar = document.querySelector('.navbar');
        if (!navbar) return;
        window.addEventListener('scroll', function () {
            if (window.scrollY > 10) {
                navbar.style.boxShadow = '0 2px 20px rgba(0,0,0,.08)';
            } else {
                navbar.style.boxShadow = '0 1px 8px rgba(0,0,0,.04)';
            }
        });
    }

    // ===== 仪表盘数字动画 =====
    function initDashboardAnim() {
        document.querySelectorAll('.stat-card .num').forEach(function (el) {
            var target = parseInt(el.textContent) || 0;
            if (target > 0) window.animateCount(el, target);
        });
    }

    // ===== 深色模式切换 =====
    function initThemeToggle() {
        var btn = document.getElementById('themeToggle');
        if (!btn) return;

        // 读取 localStorage 中的主题设置
        var saved = localStorage.getItem('tealife-theme');
        if (saved === 'dark') {
            document.documentElement.setAttribute('data-theme', 'dark');
            btn.textContent = '☀️';
        }

        btn.addEventListener('click', function () {
            var current = document.documentElement.getAttribute('data-theme');
            if (current === 'dark') {
                document.documentElement.removeAttribute('data-theme');
                btn.textContent = '🌙';
                localStorage.setItem('tealife-theme', 'light');
            } else {
                document.documentElement.setAttribute('data-theme', 'dark');
                btn.textContent = '☀️';
                localStorage.setItem('tealife-theme', 'dark');
            }
        });
    }

    // ===== 搜索自动补全 =====
    function initSearchAutocomplete() {
        var searchInput = document.getElementById('searchDrink');
        if (!searchInput) return;
        var suggestions = document.getElementById('searchSuggestions');
        var timer = null;

        searchInput.addEventListener('input', function () {
            clearTimeout(timer);
            var q = this.value.trim();
            if (q.length < 1) {
                if (suggestions) suggestions.classList.remove('show');
                return;
            }
            timer = setTimeout(function () {
                var ctx = window.location.pathname.indexOf('/') >= 0 ? '' : '/bubbletea';
                // 从当前页面获取 context path
                var baseEl = document.querySelector('link[href]');
                var ctxPath = '/bubbletea'; // 默认
                if (typeof window._ctx !== 'undefined') ctxPath = window._ctx;

                fetch(ctxPath + '/drink/suggest?q=' + encodeURIComponent(q))
                    .then(function (r) { return r.json(); })
                    .then(function (data) {
                        if (!data.length || !suggestions) { suggestions && suggestions.classList.remove('show'); return; }
                        suggestions.innerHTML = data.map(function (d) {
                            return '<a href="' + ctxPath + '/drink/detail?id=' + d.id + '">' +
                                '<img src="' + ctxPath + '/images/' + d.image + '" onerror="this.style.display=\'none\'">' +
                                '<div class="info"><div class="name">' + d.name + '</div><div class="meta">' + d.brand + '</div></div>' +
                                '<div class="price">¥' + d.price + '</div></a>';
                        }).join('');
                        suggestions.classList.add('show');
                    });
            }, 250);
        });

        // 点击外部关闭建议
        document.addEventListener('click', function (e) {
            if (suggestions && !searchInput.contains(e.target) && !suggestions.contains(e.target)) {
                suggestions.classList.remove('show');
            }
        });
    }

    // ===== 初始化 =====
    document.addEventListener('DOMContentLoaded', function () {
        initSteppers();
        initBanner();
        initScrollReveal();
        initCartForms();
        initConfirms();
        initValidation();
        initNavShadow();
        initDashboardAnim();
        initThemeToggle();
        initSearchAutocomplete();
    });
})();
