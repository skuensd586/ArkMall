/* ArkMall 主题切换：暖橙柔光（e，默认）/ 暗夜青柠（b） */
(function () {
  var KEY = 'arkmall-theme';
  var root = document.documentElement;
  var names = { e: '暖橙柔光', b: '暗夜青柠' };

  function read() {
    var q = new URLSearchParams(location.search).get('theme');
    if (q === 'b' || q === 'e') return q;
    try {
      var s = localStorage.getItem(KEY);
      if (s === 'b' || s === 'e') return s;
    } catch (err) {}
    return 'e';
  }

  function apply(t) {
    root.setAttribute('data-theme', t);
    try { localStorage.setItem(KEY, t); } catch (err) {}
    document.querySelectorAll('[data-theme-set]').forEach(function (btn) {
      btn.setAttribute('aria-current', btn.getAttribute('data-theme-set') === t ? 'true' : 'false');
    });
    document.querySelectorAll('[data-theme-label]').forEach(function (el) {
      el.textContent = names[t];
    });
  }

  apply(read());

  document.addEventListener('click', function (ev) {
    var btn = ev.target.closest ? ev.target.closest('[data-theme-set]') : null;
    if (!btn) return;
    apply(btn.getAttribute('data-theme-set'));
  });
})();
