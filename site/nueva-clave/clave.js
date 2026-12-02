(function () {
  var C = window.CUENTA || {}, $ = function (i) { return document.getElementById(i); };
  var h = new URLSearchParams(location.hash.replace(/^#/, ''));
  var q = new URLSearchParams(location.search);
  var tok = h.get('access_token');
  // Enlace nuevo: lleva token_hash y solo se canjea al guardar (las previsualizaciones de enlaces no lo gastan).
  var th = q.get('token_hash');
  history.replaceState(null, '', location.pathname);
  var KO = 'Este enlace ya no vale: ha caducado, ya se usó o pediste otro después (cada vez que pides uno nuevo, el anterior deja de funcionar). Pide uno nuevo y abre el correo más reciente.';
  function ver(id) { ['f', 'ok', 'ko'].forEach(function (x) { $(x).hidden = x !== id; }); }
  if (!tok && !th) {
    var e = h.get('error_code') || '';
    $('kotxt').textContent = /expired/.test(e) || h.get('error')
      ? KO
      : 'Este enlace no es válido. Pide uno nuevo y abre el correo más reciente.';
    return ver('ko');
  }
  ver('f');
  document.querySelectorAll('.ojo').forEach(function (b) {
    b.onclick = function () { var i = $(b.dataset.for); i.type = i.type === 'password' ? 'text' : 'password'; b.textContent = i.type === 'password' ? 'Ver' : 'Ocultar'; };
  });
  $('f').onsubmit = function (ev) {
    ev.preventDefault();
    var a = $('p1').value, b = $('p2').value, err = $('err');
    err.hidden = true;
    if (a.length < 10) { err.textContent = 'La contraseña necesita al menos 10 caracteres.'; err.hidden = false; return; }
    if (a !== b) { err.textContent = 'Las dos contraseñas no coinciden.'; err.hidden = false; return; }
    var btn = $('go'); btn.disabled = true; btn.textContent = 'Guardando…';
    var sesion = tok ? Promise.resolve(tok)
      : fetch(C.url + '/auth/v1/verify', { method: 'POST', headers: { apikey: C.key, 'Content-Type': 'application/json' }, body: JSON.stringify({ type: 'recovery', token_hash: th }) })
          .then(function (r) { return r.json().catch(function () { return {}; }).then(function (j) {
            if (r.ok && j.access_token) { tok = j.access_token; th = null; return tok; }
            throw { ko: true };
          }); });
    sesion.then(function (t) { return fetch(C.url + '/auth/v1/user', { method: 'PUT', headers: { apikey: C.key, Authorization: 'Bearer ' + t, 'Content-Type': 'application/json' }, body: JSON.stringify({ password: a }) }); })
      .then(function (r) { return r.json().catch(function () { return {}; }).then(function (j) { return { ok: r.ok, j: j }; }); })
      .then(function (r) {
        if (r.ok) return ver('ok');
        var m = (r.j.error_code || r.j.code || r.j.msg || r.j.message || '') + '';
        err.textContent = /same_password|different/.test(m) ? 'La nueva contraseña tiene que ser distinta de la anterior.'
          : /weak/.test(m) ? 'Esa contraseña es demasiado fácil de adivinar. Prueba con otra más larga.'
          : /expired|jwt|session/i.test(m) ? 'El enlace ha caducado. Pide uno nuevo desde la app o desde banderin.es.'
          : 'No ha funcionado. Inténtalo de nuevo en unos minutos.';
        err.hidden = false; btn.disabled = false; btn.textContent = 'Guardar contraseña';
      })
      .catch(function (e) { if (e && e.ko) { $('kotxt').textContent = KO; return ver('ko'); } err.textContent = 'Sin conexión. Inténtalo de nuevo.'; err.hidden = false; btn.disabled = false; btn.textContent = 'Guardar contraseña'; });
  };
})();
