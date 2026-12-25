// コピーのボタン
document.querySelectorAll('button.copy').forEach(function (b) {
  b.addEventListener('click', function () {
    var el = document.getElementById(b.dataset.target);
    var text = Array.prototype.map.call(el.querySelectorAll('.ln'), function (x) {
      return x.textContent.replace(/\n$/, '');
    }).join('\n') + '\n';
    var done = function () {
      b.textContent = 'コピーしました'; b.classList.add('done');
      setTimeout(function () { b.textContent = 'コピー'; b.classList.remove('done'); }, 1600);
    };
    if (navigator.clipboard) { navigator.clipboard.writeText(text).then(done); }
    else {
      var ta = document.createElement('textarea'); ta.value = text; document.body.appendChild(ta);
      ta.select(); document.execCommand('copy'); document.body.removeChild(ta); done();
    }
  });
});
// 「MATLAB を持っている人」「無料で試したい人」の切り替え（選んだ方を、ほかの回でも最初に出す）
(function () {
  var picks = document.querySelectorAll('.pick');
  if (!picks.length) return;
  document.documentElement.classList.add('js');
  function show(name, save) {
    picks.forEach(function (b) { b.setAttribute('aria-selected', b.dataset.panel === name ? 'true' : 'false'); });
    document.querySelectorAll('.panel').forEach(function (p) { p.hidden = p.dataset.panel !== name; });
    if (save) { try { localStorage.setItem('panel', name); } catch (e) {} }
  }
  var first = location.hash.replace('#', '');
  if (first !== 'matlab' && first !== 'octave') { try { first = localStorage.getItem('panel'); } catch (e) { first = ''; } }
  show(first === 'octave' ? 'octave' : 'matlab', false);
  picks.forEach(function (b) { b.addEventListener('click', function () { show(b.dataset.panel, true); }); });
})();
// 一覧の検索と、目的で絞り込み
(function () {
  var q = document.getElementById('q');
  if (!q) return;
  var eps = document.querySelectorAll('.ep');
  var chips = document.querySelectorAll('.chip');
  var count = document.getElementById('count');
  var none = document.getElementById('none');
  var cur = '';
  function apply() {
    var words = q.value.toLowerCase().split(/\s+/).filter(Boolean);
    var shown = 0;
    eps.forEach(function (li) {
      var ok = (!cur || li.dataset.p.indexOf(cur) >= 0) &&
        words.every(function (w) { return li.dataset.s.indexOf(w) >= 0; });
      li.hidden = !ok; if (ok) shown++;
    });
    count.textContent = shown + ' 本';
    none.hidden = shown > 0;
  }
  q.addEventListener('input', apply);
  chips.forEach(function (c) {
    c.addEventListener('click', function () {
      chips.forEach(function (x) { x.classList.remove('on'); });
      c.classList.add('on'); cur = c.dataset.p; apply();
    });
  });
  apply();
})();
