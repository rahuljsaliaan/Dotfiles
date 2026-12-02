/* flipbook-explainer runtime. Two parts:
   1. Stepping scenes: a .scene's beats (<li data-on="k1 k2">) light the diagram parts (data-k) one beat
      at a time, on a timer while the scene is on screen; Back / Pause / Next and a click on a beat steer it.
   2. The flip book: the .wrap document becomes pages that slide sideways, never scroll, with chapter
      covers, a Contents dialog, page dots coloured by chapter, arrow keys, swipes, a hash per page and a
      dark/light switch. Without this script the page still reads as one scrolling document.
   window.flipbook.audit() reports any page that only fits by shrinking (a page to split or re-lay out). */
(function(){
  var reduce = false;
  try { reduce = window.matchMedia('(prefers-reduced-motion: reduce)').matches; } catch (e) {}

  /* ---------- 1. stepping scenes ---------- */
  document.querySelectorAll('.scene').forEach(function(scene){
    var beats = Array.prototype.slice.call(scene.querySelectorAll('.beats li'));
    if (!beats.length) return;
    var parts = Array.prototype.slice.call(scene.querySelectorAll('[data-k]'));
    var pos = scene.querySelector('.ctl-pos');
    var playBtn = scene.querySelector('.ctl-play');
    var i = -1, timer = null, playing = !reduce, visible = false;
    function render(){
      if (i < 0){
        scene.classList.remove('stepping');
        parts.forEach(function(p){ p.classList.remove('lit'); });
        beats.forEach(function(b){ b.classList.remove('now'); });
        if (pos) pos.textContent = 'all ' + beats.length + ' steps';
        return;
      }
      scene.classList.add('stepping');
      var on = (beats[i].getAttribute('data-on') || '').split(/\s+/);
      parts.forEach(function(p){
        var ks = p.getAttribute('data-k').split(/\s+/);
        p.classList.toggle('lit', ks.some(function(k){ return on.indexOf(k) >= 0; }));
      });
      beats.forEach(function(b, j){ b.classList.toggle('now', j === i); });
      if (pos) pos.textContent = 'step ' + (i + 1) + ' of ' + beats.length;
    }
    function next(){ i = (i + 1 >= beats.length) ? -1 : i + 1; render(); }
    function prev(){ i = (i - 1 < -1) ? beats.length - 1 : i - 1; render(); }
    function sync(){
      if (!playBtn) return;
      playBtn.textContent = playing ? 'Pause' : 'Play';
      playBtn.setAttribute('aria-pressed', String(playing));
    }
    function tick(){
      clearTimeout(timer);
      if (!(playing && visible)) return;
      timer = setTimeout(function(){ next(); tick(); }, i < 0 ? 2400 : 3800);
    }
    var n = scene.querySelector('.ctl-next'), p = scene.querySelector('.ctl-prev');
    if (n) n.addEventListener('click', function(){ playing = false; sync(); next(); tick(); });
    if (p) p.addEventListener('click', function(){ playing = false; sync(); prev(); tick(); });
    if (playBtn) playBtn.addEventListener('click', function(){ playing = !playing; sync(); tick(); });
    beats.forEach(function(b, j){ b.addEventListener('click', function(){ playing = false; sync(); i = j; render(); tick(); }); });
    if ('IntersectionObserver' in window){
      new IntersectionObserver(function(es){ visible = es[0].isIntersecting; tick(); }, { threshold: 0.3 }).observe(scene);
    } else { visible = true; tick(); }
    sync(); render();
  });
  if (reduce){
    document.querySelectorAll('svg').forEach(function(s){ if (s.pauseAnimations) s.pauseAnimations(); });
  }

  /* ---------- 2. the flip book ---------- */
  var wrap = document.querySelector('.wrap');
  if (!wrap) return;
  var PART_COLORS = ['var(--slate)', 'var(--blue)', 'var(--orange)', 'var(--green)', 'var(--purple)', 'var(--pink)', 'var(--teal)'];
  var pages = [];
  var chapter = { n: 0, label: 'Start', pages: [] };
  var chapters = [chapter];
  function add(key, chap){
    var el = document.createElement('div'); el.className = 'book-page'; el.hidden = true;
    var inner = document.createElement('div'); inner.className = 'page-inner'; el.appendChild(inner);
    var p = { el: el, inner: inner, key: key, chap: chap };
    pages.push(p); chap.pages.push(p);
    return p;
  }
  var partNo = 0;
  Array.prototype.slice.call(wrap.children).forEach(function(node){
    if (node.classList.contains('hero')) { add('start', chapter).inner.appendChild(node); return; }
    if (node.classList.contains('part')) {
      partNo += 1;
      var h = node.querySelector('h2');
      chapter = { n: partNo, label: 'Part ' + partNo + ' · ' + (h ? h.textContent : ''), pages: [] };
      chapters.push(chapter);
      var cp = add('part-' + partNo, chapter);
      cp.cover = true; cp.el.classList.add('chap');
      cp.inner.appendChild(node);
      cp.list = document.createElement('div'); cp.list.className = 'chap-list';
      cp.inner.appendChild(cp.list);
      return;
    }
    if (node.tagName === 'SECTION') {
      var base = node.id || ('page-' + pages.length);
      add(base, chapter).inner.appendChild(node);
      // A child marked data-pg (or a .piece) gets a page of its own, right after its section's page.
      var k = 1;
      Array.prototype.slice.call(node.children).forEach(function(ch){
        if (!(ch.hasAttribute('data-pg') || ch.classList.contains('piece'))) return;
        k += 1;
        var s = document.createElement('section'); s.id = base + '-' + k;
        s.appendChild(ch);
        add(base + '-' + k, chapter).inner.appendChild(s);
      });
      return;
    }
    if (node.tagName === 'FOOTER' && pages.length) pages[pages.length - 1].inner.appendChild(node);
  });
  if (pages.length < 2) return;
  pages.forEach(function(p){
    var h = p.inner.querySelector('h2, h3');
    p.title = p.key === 'start' ? 'Start' : (h ? h.textContent.trim() : p.key);
  });
  chapters.forEach(function(c){
    var cover = c.pages[0];
    if (!cover || !cover.cover) return;
    c.pages.slice(1).forEach(function(p){
      var b = document.createElement('button'); b.type = 'button';
      var n = document.createElement('span'); n.className = 'n'; n.textContent = String(pages.indexOf(p) + 1);
      var t = document.createElement('span'); t.textContent = p.title;
      b.appendChild(n); b.appendChild(t);
      b.style.setProperty('--c', PART_COLORS[c.n % PART_COLORS.length]);
      b.addEventListener('click', function(){ go(pages.indexOf(p)); });
      cover.list.appendChild(b);
    });
  });
  var heroH1 = wrap.querySelector('.hero h1');
  var bookTitle = wrap.getAttribute('data-book-title') || (heroH1 ? heroH1.textContent.trim() : document.title);
  var book = document.createElement('div'); book.className = 'book';
  book.innerHTML =
    '<div class="book-top"><div class="bt-left"><span class="bt-title"></span><span class="bt-chap"></span></div>' +
    '<div class="bt-right"><span class="bt-count"></span>' +
    '<button type="button" class="bt-theme"><svg viewBox="0 0 24 24" aria-hidden="true"><use href="#i-sun"/></svg><span></span></button>' +
    '<button type="button" class="bt-menu" aria-haspopup="dialog">Contents</button></div></div>' +
    '<div class="book-stage"></div>' +
    '<div class="book-bot"><button type="button" class="bb-prev"></button><div class="bb-dots" aria-label="Pages"></div><button type="button" class="bb-next"></button></div>' +
    '<div class="book-toc" hidden><div class="toc-card" role="dialog" aria-label="Contents"><div class="toc-head"><span>Contents</span><button type="button" class="toc-close">Close</button></div><div class="toc-list"></div></div></div>';
  book.querySelector('.bt-title').textContent = bookTitle;
  var stage = book.querySelector('.book-stage');
  pages.forEach(function(p){ stage.appendChild(p.el); });
  var dots = book.querySelector('.bb-dots');
  pages.forEach(function(p, i){
    var d = document.createElement('button'); d.type = 'button';
    d.title = (i + 1) + '. ' + p.title; d.setAttribute('aria-label', d.title);
    d.style.setProperty('--c', PART_COLORS[p.chap.n % PART_COLORS.length]);
    d.addEventListener('click', function(){ go(i); });
    dots.appendChild(d); p.dot = d;
  });
  var tocList = book.querySelector('.toc-list');
  chapters.forEach(function(c){
    var h = document.createElement('h4'); h.textContent = c.label; tocList.appendChild(h);
    c.pages.forEach(function(p){
      var b = document.createElement('button'); b.type = 'button';
      b.textContent = (pages.indexOf(p) + 1) + '. ' + p.title;
      b.addEventListener('click', function(){ closeToc(); go(pages.indexOf(p)); });
      tocList.appendChild(b); p.tocBtn = b;
    });
  });
  document.body.appendChild(book);
  wrap.hidden = true;
  document.body.classList.add('booked');

  /* Theme: dark by default; the choice is remembered when storage works, and the page is dark when it doesn't. */
  var themeB = book.querySelector('.bt-theme');
  function theme(){ return document.documentElement.getAttribute('data-theme') === 'light' ? 'light' : 'dark'; }
  function syncTheme(){
    var t = theme(), other = t === 'dark' ? 'light' : 'dark';
    themeB.querySelector('use').setAttribute('href', t === 'dark' ? '#i-sun' : '#i-moon');
    themeB.querySelector('span').textContent = other === 'light' ? 'Light' : 'Dark';
    themeB.setAttribute('aria-label', 'Switch to the ' + other + ' theme');
  }
  themeB.addEventListener('click', function(){
    var t = theme() === 'dark' ? 'light' : 'dark';
    document.documentElement.setAttribute('data-theme', t);
    try { localStorage.setItem('lavish-theme', t); } catch (e) {}
    syncTheme();
  });
  syncTheme();

  var idx = -1;
  var slideMs = reduce ? 0 : 380;
  var chapEl = book.querySelector('.bt-chap'), count = book.querySelector('.bt-count');
  var prevB = book.querySelector('.book-bot .bb-prev'), nextB = book.querySelector('.book-bot .bb-next');
  var toc = book.querySelector('.book-toc');
  /* Fit a page to the screen: full width up to 1180px, full height; the diagrams take the height left
     over (CSS). Only when the content cannot fit at all (a phone) is the page scaled down, never scrolled. */
  function fit(p){
    var el = p.el, inner = p.inner, pad = 16;
    var W = el.clientWidth, H = el.clientHeight;
    if (!W || !H) return null;
    var w = Math.min(1180, W - 2 * pad), h = H - 2 * pad;
    inner.style.transform = 'none';
    inner.style.width = w + 'px'; inner.style.height = h + 'px';
    inner.style.left = Math.round((W - w) / 2) + 'px'; inner.style.top = pad + 'px';
    // Measured top-aligned: centred content overflows above the top too, where scrollHeight cannot see it.
    inner.classList.add('fb-measure');
    var need = inner.scrollHeight, wide = inner.scrollWidth;
    inner.classList.remove('fb-measure');
    var scale = 1;
    if (need > h + 2) {
      inner.style.height = need + 'px';
      scale = h / need;
      inner.style.transform = 'scale(' + scale + ')';
    }
    return { key: p.key, title: p.title, need: need, room: h, scale: Number(scale.toFixed(3)), overflowX: wide > w + 2 };
  }
  function short(t){ return t.length > 36 ? t.slice(0, 35) + '…' : t; }
  function go(i, fromHash){
    if (i < 0 || i >= pages.length || i === idx) return;
    var dir = i > idx ? 'in-next' : 'in-prev';
    if (idx >= 0) {
      var old = pages[idx].el;
      old.classList.remove('in-next', 'in-prev', 'out-next', 'out-prev'); void old.offsetWidth;
      old.classList.add(dir === 'in-next' ? 'out-next' : 'out-prev');
      setTimeout(function(){ old.classList.remove('out-next', 'out-prev'); if (pages[idx].el !== old) old.hidden = true; }, slideMs);
    }
    var p = pages[i]; idx = i;
    p.el.hidden = false; p.el.scrollTop = 0; fit(p);
    p.el.classList.remove('in-next', 'in-prev', 'out-next', 'out-prev'); void p.el.offsetWidth; p.el.classList.add(dir);
    chapEl.textContent = p.chap.label;
    count.textContent = (i + 1) + ' / ' + pages.length;
    pages.forEach(function(q, j){
      if (j === i) { q.dot.setAttribute('aria-current', 'page'); q.tocBtn.setAttribute('aria-current', 'page'); }
      else { q.dot.removeAttribute('aria-current'); q.tocBtn.removeAttribute('aria-current'); }
    });
    prevB.disabled = i === 0; nextB.disabled = i === pages.length - 1;
    prevB.textContent = i > 0 ? '‹ ' + short(pages[i - 1].title) : '‹ Back';
    nextB.textContent = i < pages.length - 1 ? short(pages[i + 1].title) + ' ›' : 'The end';
    if (!fromHash && location.hash.slice(1) !== p.key) { try { location.hash = p.key; } catch (e) {} }
  }
  function pageFor(hash){
    if (!hash) return 0;
    for (var i = 0; i < pages.length; i++) if (pages[i].key === hash) return i;
    var el = document.getElementById(hash);
    var pe = el ? el.closest('.book-page') : null;
    for (var j = 0; j < pages.length; j++) if (pages[j].el === pe) return j;
    return 0;
  }
  window.addEventListener('hashchange', function(){ go(pageFor(location.hash.slice(1)), true); });
  var rq = 0;
  function refit(){ if (idx >= 0) fit(pages[idx]); }
  window.addEventListener('resize', function(){ cancelAnimationFrame(rq); rq = requestAnimationFrame(refit); });
  window.addEventListener('load', refit);
  if (document.fonts && document.fonts.ready) document.fonts.ready.then(refit);
  prevB.addEventListener('click', function(){ go(idx - 1); });
  nextB.addEventListener('click', function(){ go(idx + 1); });
  function openToc(){ toc.hidden = false; var c = toc.querySelector('[aria-current="page"]') || toc.querySelector('button'); if (c) c.focus(); }
  function closeToc(){ toc.hidden = true; }
  book.querySelector('.bt-menu').addEventListener('click', openToc);
  book.querySelector('.toc-close').addEventListener('click', closeToc);
  toc.addEventListener('click', function(e){ if (e.target === toc) closeToc(); });
  var startB = book.querySelector('.book-start');
  if (startB) startB.addEventListener('click', function(){ go(1); });
  document.addEventListener('keydown', function(e){
    if (e.altKey || e.ctrlKey || e.metaKey) return;
    if (!toc.hidden) { if (e.key === 'Escape') closeToc(); return; }
    var t = e.target;
    if (t && (t.tagName === 'INPUT' || t.tagName === 'TEXTAREA' || t.isContentEditable)) return;
    if (e.key === 'ArrowRight' || e.key === 'PageDown') { e.preventDefault(); go(idx + 1); }
    else if (e.key === 'ArrowLeft' || e.key === 'PageUp') { e.preventDefault(); go(idx - 1); }
    else if (e.key === 'Home') { go(0); }
    else if (e.key === 'End') { go(pages.length - 1); }
  });
  var sx = null, sy = 0;
  stage.addEventListener('touchstart', function(e){
    if (e.touches.length !== 1 || e.target.closest('.dia-wrap, .matrix, .vs, table')) { sx = null; return; }
    sx = e.touches[0].clientX; sy = e.touches[0].clientY;
  }, { passive: true });
  stage.addEventListener('touchend', function(e){
    if (sx === null) return;
    var t = e.changedTouches[0], dx = t.clientX - sx, dy = t.clientY - sy; sx = null;
    if (Math.abs(dx) > 60 && Math.abs(dx) > 1.5 * Math.abs(dy)) go(idx + (dx < 0 ? 1 : -1));
  }, { passive: true });

  /* For checking a page after building it: every page at the current window size, and whether it
     needed shrinking (scale < 1) or runs wider than the screen. Both mean: split the page or re-lay it out. */
  window.flipbook = {
    pages: pages,
    go: go,
    audit: function(){
      var here = idx, out = [];
      pages.forEach(function(p){
        var was = p.el.hidden; p.el.hidden = false;
        var r = fit(p); if (r) out.push(r);
        p.el.hidden = was;
      });
      if (here >= 0) fit(pages[here]);
      return { viewport: window.innerWidth + 'x' + window.innerHeight, pages: out.length,
               problems: out.filter(function(r){ return r.scale < 1 || r.overflowX; }) };
    }
  };
  go(pageFor(location.hash.slice(1)), true);
})();
