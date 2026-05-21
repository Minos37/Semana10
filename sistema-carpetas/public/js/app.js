document.addEventListener('DOMContentLoaded', () => {
    const fiscaliaSelects = document.querySelectorAll('[data-target]');

    fiscaliaSelects.forEach((select) => {
        const targetSelector = select.dataset.target;
        const target = document.querySelector(targetSelector);

        if (!target) {
            return;
        }

        const loadDespachos = async (fiscaliaId) => {
            target.innerHTML = '<option value="" disabled selected>Cargando despachos...</option>';

            if (!fiscaliaId) {
                target.innerHTML = '<option value="">Seleccione una fiscalía</option>';
                return;
            }

            try {
                const response = await fetch(`index.php?controller=despacho&action=getByFiscalia&fiscalia_id=${encodeURIComponent(fiscaliaId)}`);
                const despachos = await response.json();
                const selected = target.dataset.selected || '';

                target.innerHTML = '<option value="">Seleccione</option>';
                despachos.forEach((despacho) => {
                    const option = document.createElement('option');
                    option.value = despacho.id;
                    option.textContent = despacho.nombre;
                    if (String(selected) === String(despacho.id)) {
                        option.selected = true;
                    }
                    target.appendChild(option);
                });
            } catch (error) {
                target.innerHTML = '<option value="">No se pudieron cargar los despachos</option>';
            }
        };

        select.addEventListener('change', () => {
            target.dataset.selected = '';
            loadDespachos(select.value);
        });

        if (select.value) {
            loadDespachos(select.value);
        }
    });

    const btnBuscar = document.getElementById('btnBuscarCarpeta');
    const inputBuscar = document.getElementById('buscarNroCarpeta');
    const resultado = document.getElementById('resultadoCarpeta');
    const carpetaId = document.getElementById('carpetaId');

    if (btnBuscar && inputBuscar && resultado && carpetaId) {
        btnBuscar.addEventListener('click', async () => {
            const numero = inputBuscar.value.trim();

            if (!numero) {
                resultado.className = 'alert alert-warning';
                resultado.textContent = 'Ingrese un número de carpeta para buscar.';
                resultado.classList.remove('d-none');
                return;
            }

            const originalText = btnBuscar.innerHTML;
            btnBuscar.disabled = true;
            btnBuscar.innerHTML = '<span class="spinner-border spinner-border-sm" role="status"></span> Buscando...';

            try {
                const response = await fetch(`index.php?controller=prestamo&action=buscarCarpeta&nro_carpeta_fiscal=${encodeURIComponent(numero)}`);
                const carpeta = await response.json();

                if (!carpeta) {
                    carpetaId.value = '';
                    resultado.className = 'alert alert-danger';
                    resultado.textContent = 'No se encontró una carpeta disponible para préstamo con ese número.';
                    resultado.classList.remove('d-none');
                    return;
                }

                carpetaId.value = carpeta.id;
                resultado.className = 'alert alert-light border-0 shadow-sm'; // Mantener el estilo de alerta ligera
                resultado.style.borderLeft = '5px solid #114c5f'; // Nuevo color principal
                resultado.innerHTML = `
                    <div class="d-flex justify-content-between align-items-center">
                        <div>
                            <h6 class="mb-1" style="color: #114c5f;"><strong>${carpeta.nro_carpeta_fiscal}</strong></h6>
                            <p class="mb-0 small text-muted">Imputado: ${carpeta.imputado}</p>
                            <p class="mb-0 small text-muted">Fiscalía: ${carpeta.fiscalia_codigo} - ${carpeta.despacho_nombre}</p>
                        </div>
                        <span class="badge rounded-pill" style="background-color: #114c5f;">Disponible</span>
                    </div>`;
                resultado.classList.remove('d-none');
            } catch (error) {
                carpetaId.value = '';
                resultado.className = 'alert alert-danger';
                resultado.textContent = 'Ocurrió un error al buscar la carpeta.';
                resultado.classList.remove('d-none');
            } finally {
                btnBuscar.disabled = false;
                btnBuscar.innerHTML = originalText;
            }
        });
    }
});
