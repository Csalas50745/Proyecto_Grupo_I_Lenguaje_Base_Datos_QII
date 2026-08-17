(function () {
    var hoy = document.getElementById('fecha-hoy');
    if (hoy) {
        var fecha = new Date().toLocaleDateString('es-CR', {
            weekday: 'long',
            year: 'numeric',
            month: 'long',
            day: 'numeric'
        });
        hoy.textContent = fecha.charAt(0).toUpperCase() + fecha.slice(1);
    }

    var enlaces = Array.prototype.slice.call(document.querySelectorAll('.nav-link[data-ruta]'));
    var mejor = '';
    var objetivo = null;

    enlaces.forEach(function (enlace) {
        var ruta = enlace.getAttribute('data-ruta');
        var coincide = false;
        if (ruta === '/') {
            coincide = window.location.pathname === '/';
        } else {
            coincide = window.location.pathname.indexOf(ruta) === 0;
        }
        if (coincide && ruta.length > mejor.length) {
            mejor = ruta;
            objetivo = enlace;
        }
    });

    if (objetivo) {
        objetivo.classList.add('activo');
    }

    var avisos = document.querySelectorAll('#mensajes-flash .alert');
    avisos.forEach(function (aviso) {
        var temporizador = null;

        function cerrar() {
            if (temporizador) {
                return;
            }
            temporizador = window.setTimeout(function () {
                aviso.classList.add('cerrandose');
                window.setTimeout(function () {
                    if (aviso.parentNode) {
                        aviso.parentNode.removeChild(aviso);
                    }
                }, 420);
            }, 5200);
        }

        aviso.addEventListener('mouseenter', function () {
            if (temporizador) {
                window.clearTimeout(temporizador);
                temporizador = null;
            }
        });
        aviso.addEventListener('mouseleave', cerrar);
        cerrar();
    });
})();