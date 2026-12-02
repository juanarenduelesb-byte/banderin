// Enlaces de «recuperar contraseña» que llegan a la portada (pedidos desde la app): llévalos a la página de nueva contraseña.
(function () {
  var h = location.hash, q = location.search;
  if (/(^|[#&])type=recovery(&|$)/.test(h) || (/cuenta=nueva/.test(q) && /(access_token|error)=/.test(h)))
    location.replace('/nueva-clave/' + q + h);
})();
