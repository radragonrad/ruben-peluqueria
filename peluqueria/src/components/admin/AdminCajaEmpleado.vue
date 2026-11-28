<template>
  <div class="caja-empleado">
    <header class="cabecera">
      <div>
        <h1>Mi caja de hoy</h1>
        <p class="subtitulo">{{ fechaHoy }}<template v-if="peluqueroActivo"> · {{ peluqueroActivo.nombre }}</template></p>
      </div>
      <div class="acciones">
        <button class="btn-refrescar" @click="cargar" :disabled="cargando" title="Actualizar">
          <i class="fas fa-sync-alt" :class="{ 'fa-spin': cargando }"></i>
        </button>
        <button class="btn-ingreso" @click="abrirModalIngreso">
          <i class="fas fa-plus-circle"></i> Registrar ingreso
        </button>
      </div>
    </header>

    <div v-if="error" class="aviso-error"><i class="fas fa-exclamation-circle"></i> {{ error }}</div>

    <template v-else>
      <!-- Resumen -->
      <div class="stats">
        <div class="stat verde">
          <span class="stat-label">Total de hoy</span>
          <strong>{{ euro(datos.total_cobrado) }}</strong>
          <small>Citas + ventas extra<template v-if="datos.total_tienda > 0"> + tienda</template></small>
        </div>
        <div class="stat azul">
          <span class="stat-label">Cobrado en citas</span>
          <strong>{{ euro(datos.total_citas) }}</strong>
          <small>{{ plural(datos.citas.length, 'cita completada', 'citas completadas') }}</small>
        </div>
        <div class="stat morado">
          <span class="stat-label">Ventas extra</span>
          <strong>{{ euro(datos.total_extras) }}</strong>
          <small>{{ plural(datos.ingresos.length, 'ingreso registrado', 'ingresos registrados') }}</small>
        </div>
        <div class="stat ambar">
          <span class="stat-label">Por cobrar hoy</span>
          <strong>{{ euro(datos.pendientes.importe) }}</strong>
          <small>{{ plural(datos.pendientes.n, 'cita pendiente', 'citas pendientes') }}</small>
        </div>
      </div>

      <!-- Por método de pago -->
      <div class="metodos">
        <div v-for="m in metodos" :key="m.clave" class="metodo" :class="m.clave">
          <i :class="m.icono"></i>
          <div>
            <span>{{ m.nombre }}</span>
            <strong>{{ euro(datos.por_metodo[m.clave]) }}</strong>
          </div>
        </div>
      </div>
      <p v-if="datos.por_metodo.deuda > 0" class="nota-deuda">
        <i class="fas fa-info-circle"></i> Lo anotado como deuda no cuenta como cobrado hasta que se liquide.
      </p>

      <!-- Mis servicios de hoy -->
      <section class="tarjeta">
        <h2>Mis servicios de hoy</h2>
        <div v-if="!datos.citas.length" class="vacio">Todavía no has completado ninguna cita hoy.</div>
        <table v-else>
          <thead>
            <tr><th>Hora</th><th>Cliente</th><th>Servicio</th><th>Pago</th><th class="der">Importe</th></tr>
          </thead>
          <tbody>
            <tr v-for="c in datos.citas" :key="c.id">
              <td data-label="Hora">{{ c.hora.substring(0, 5) }}</td>
              <td data-label="Cliente"><strong>{{ c.cliente }}</strong></td>
              <td data-label="Servicio">
                {{ c.servicio }}
                <small v-if="c.productos" class="productos-linea"><i class="fas fa-shopping-bag"></i> {{ c.productos }}</small>
              </td>
              <td data-label="Pago"><span class="pill" :class="claseMetodo(c.metodo_pago)">{{ c.metodo_pago || '—' }}</span></td>
              <td data-label="Importe" class="der"><strong>{{ euro(c.importe) }}</strong></td>
            </tr>
          </tbody>
        </table>
      </section>

      <!-- Pedidos de la tienda online que he entregado hoy -->
      <section v-if="datos.tienda && datos.tienda.length" class="tarjeta">
        <h2>Pedidos de la tienda que he entregado hoy · {{ euro(datos.total_tienda) }}</h2>
        <table>
          <thead>
            <tr><th>Cliente</th><th>Productos</th><th>Pago</th><th class="der">Importe</th></tr>
          </thead>
          <tbody>
            <tr v-for="t in datos.tienda" :key="t.id">
              <td data-label="Cliente"><strong>{{ t.cliente }}</strong></td>
              <td data-label="Productos">{{ t.productos }}</td>
              <td data-label="Pago"><span class="pill" :class="claseMetodo(t.metodo_pago)">{{ nombreMetodo(t.metodo_pago) }}</span></td>
              <td data-label="Importe" class="der"><strong>{{ euro(t.total) }}</strong></td>
            </tr>
          </tbody>
        </table>
      </section>

      <!-- Mis ingresos de hoy -->
      <section class="tarjeta">
        <h2>Ingresos que he registrado hoy</h2>
        <div v-if="!datos.ingresos.length" class="vacio">
          No has registrado ningún ingreso hoy. Usa «Registrar ingreso» para anotar una venta extra (bebida, producto, extra...).
        </div>
        <table v-else>
          <thead>
            <tr><th>Hora</th><th>Concepto</th><th>Pago</th><th class="der">Importe</th><th></th></tr>
          </thead>
          <tbody>
            <tr v-for="i in datos.ingresos" :key="i.id">
              <td data-label="Hora">{{ horaDe(i.fecha) }}</td>
              <td data-label="Concepto"><strong>{{ i.concepto }}</strong></td>
              <td data-label="Pago"><span class="pill" :class="claseMetodo(i.metodo_pago)">{{ nombreMetodo(i.metodo_pago) }}</span></td>
              <td data-label="Importe" class="der ingreso">+{{ euro(i.importe) }}</td>
              <td class="der">
                <button class="btn-borrar" @click="pedirBorrado(i)" title="Borrar este ingreso"><i class="fas fa-trash"></i></button>
              </td>
            </tr>
          </tbody>
        </table>
      </section>
    </template>

    <!-- Modal: registrar ingreso -->
    <div v-if="modalIngreso" class="overlay" @click.self="modalIngreso = false">
      <div class="modal">
        <div class="modal-cab">
          <h3>Registrar ingreso</h3>
          <button class="cerrar" @click="modalIngreso = false">&times;</button>
        </div>
        <div class="modal-cuerpo">
          <label>Concepto</label>
          <input v-model="form.concepto" placeholder="Ej: bebida, cera mate, barba..." maxlength="255" @keyup.enter="guardarIngreso">
          <div class="fila-dos">
            <div>
              <label>Importe (€)</label>
              <input type="number" v-model="form.importe" step="0.01" min="0" placeholder="0.00" @keyup.enter="guardarIngreso">
            </div>
            <div>
              <label>Cobrado con</label>
              <select v-model="form.metodo_pago">
                <option value="efectivo">Efectivo</option>
                <option value="tarjeta">Tarjeta</option>
                <option value="bizzum">Bizum</option>
              </select>
            </div>
          </div>
          <p v-if="errorForm" class="error-form">{{ errorForm }}</p>
        </div>
        <div class="modal-pie">
          <button class="btn-guardar" @click="guardarIngreso" :disabled="guardando">
            {{ guardando ? 'Guardando...' : 'Registrar ingreso' }}
          </button>
          <button class="btn-cancelar" @click="modalIngreso = false">Cancelar</button>
        </div>
      </div>
    </div>

    <!-- Modal: confirmar borrado -->
    <div v-if="ingresoABorrar" class="overlay" @click.self="ingresoABorrar = null">
      <div class="modal modal-pequeno">
        <div class="icono-aviso"><i class="fas fa-exclamation-triangle"></i></div>
        <h3>¿Borrar este ingreso?</h3>
        <p>«{{ ingresoABorrar.concepto }}» · {{ euro(ingresoABorrar.importe) }}</p>
        <div class="modal-pie fila">
          <button class="btn-cancelar" @click="ingresoABorrar = null">No, mantener</button>
          <button class="btn-peligro" @click="borrarIngreso">Sí, borrar</button>
        </div>
      </div>
    </div>

    <!-- Aviso -->
    <Transition name="fade">
      <div v-if="toast.msg" class="toast" :class="toast.tipo">
        <i :class="toast.tipo === 'ok' ? 'fas fa-check-circle' : 'fas fa-exclamation-circle'"></i> {{ toast.msg }}
      </div>
    </Transition>
  </div>
</template>

<script setup>
import { ref, computed, inject, onMounted, watch } from 'vue';

// Peluquero con el que se está trabajando (un empleado siempre es él mismo; el servidor lo confirma)
const peluqueroActivo = inject('peluqueroActivo', ref(null));

const datos = ref({
  citas: [], total_citas: 0, ingresos: [], total_extras: 0, total_cobrado: 0,
  por_metodo: { efectivo: 0, tarjeta: 0, bizum: 0, deuda: 0 },
  pendientes: { n: 0, importe: 0 },
});
const cargando = ref(false);
const error = ref('');

const modalIngreso = ref(false);
const form = ref({ concepto: '', importe: '', metodo_pago: 'efectivo' });
const errorForm = ref('');
const guardando = ref(false);
const ingresoABorrar = ref(null);
const toast = ref({ msg: '', tipo: 'ok' });
let toastTimer = null;

const metodos = [
  { clave: 'efectivo', nombre: 'Efectivo', icono: 'fas fa-money-bill-wave' },
  { clave: 'tarjeta',  nombre: 'Tarjeta',  icono: 'fas fa-credit-card' },
  { clave: 'bizum',    nombre: 'Bizum',    icono: 'fas fa-mobile-alt' },
  { clave: 'deuda',    nombre: 'Deuda',    icono: 'fas fa-user-clock' },
];

const fechaHoy = computed(() => {
  const t = new Date().toLocaleDateString('es-ES', { weekday: 'long', day: 'numeric', month: 'long', year: 'numeric' });
  return t.charAt(0).toUpperCase() + t.slice(1);
});

const euro = (v) => Number(v || 0).toLocaleString('es-ES', { style: 'currency', currency: 'EUR' });
const plural = (n, uno, varios) => `${n} ${n === 1 ? uno : varios}`;
const horaDe = (f) => (f ? f.substring(11, 16) : '');
const claseMetodo = (m) => {
  const k = String(m || '').toLowerCase();
  return k === 'bizzum' ? 'bizum' : k;
};
const nombreMetodo = (m) => {
  const k = claseMetodo(m);
  return k ? k.charAt(0).toUpperCase() + k.slice(1) : '—';
};

const avisar = (msg, tipo = 'ok') => {
  if (toastTimer) clearTimeout(toastTimer);
  toast.value = { msg, tipo };
  toastTimer = setTimeout(() => { toast.value.msg = ''; }, 3500);
};

const cargar = async () => {
  cargando.value = true;
  error.value = '';
  try {
    const pid = peluqueroActivo.value?.id ?? '';
    const res = await fetch(`/backend/api/caja_empleado.php?peluquero_id=${pid}`, { credentials: 'include' });
    const data = await res.json();
    if (!res.ok || data.success === false) throw new Error(data.message || 'No se pudo cargar tu caja.');
    datos.value = data;
  } catch (e) {
    error.value = e.message;
  } finally {
    cargando.value = false;
  }
};

const abrirModalIngreso = () => {
  form.value = { concepto: '', importe: '', metodo_pago: 'efectivo' };
  errorForm.value = '';
  modalIngreso.value = true;
};

const guardarIngreso = async () => {
  if (guardando.value) return;
  errorForm.value = '';
  if (!form.value.concepto.trim()) { errorForm.value = 'Indica el concepto del ingreso.'; return; }
  if (!(Number(form.value.importe) > 0)) { errorForm.value = 'El importe debe ser mayor que 0.'; return; }

  guardando.value = true;
  try {
    const pid = peluqueroActivo.value?.id ?? '';
    const res = await fetch(`/backend/api/caja_empleado.php?peluquero_id=${pid}`, {
      method: 'POST',
      credentials: 'include',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(form.value),
    });
    const data = await res.json();
    if (!res.ok || data.success === false) throw new Error(data.message || 'No se pudo registrar el ingreso.');
    modalIngreso.value = false;
    avisar('Ingreso registrado');
    await cargar();
  } catch (e) {
    errorForm.value = e.message;
  } finally {
    guardando.value = false;
  }
};

const pedirBorrado = (i) => { ingresoABorrar.value = i; };

const borrarIngreso = async () => {
  const i = ingresoABorrar.value;
  if (!i) return;
  ingresoABorrar.value = null;
  try {
    const pid = peluqueroActivo.value?.id ?? '';
    const res = await fetch(`/backend/api/caja_empleado.php?id=${i.id}&peluquero_id=${pid}`, { method: 'DELETE', credentials: 'include' });
    const data = await res.json();
    if (!res.ok || data.success === false) throw new Error(data.message || 'No se pudo borrar el ingreso.');
    avisar('Ingreso borrado');
    await cargar();
  } catch (e) {
    avisar(e.message, 'error');
  }
};

// Si el administrador cambia de peluquero en el menú lateral, se recarga la caja de ese peluquero
watch(() => peluqueroActivo.value?.id, cargar);
onMounted(cargar);
</script>

<style scoped>
.caja-empleado { padding: 20px 32px; background: #f8fafc; min-height: 100vh; box-sizing: border-box; }

.cabecera { display: flex; justify-content: space-between; align-items: flex-start; gap: 16px; margin-bottom: 24px; flex-wrap: wrap; }
.cabecera h1 { margin: 0; font-size: 1.7rem; color: #1e293b; }
.subtitulo { margin: 4px 0 0; color: #64748b; font-size: 0.9rem; }
.acciones { display: flex; gap: 10px; align-items: center; }

.btn-refrescar { width: 42px; height: 42px; border-radius: 12px; border: 1px solid #e2e8f0; background: white; color: #64748b; cursor: pointer; }
.btn-refrescar:hover:not(:disabled) { color: #e75480; border-color: #e75480; }
.btn-ingreso { display: inline-flex; align-items: center; gap: 8px; padding: 12px 20px; border: none; border-radius: 12px; background: #2ecc71; color: white; font-weight: 700; cursor: pointer; box-shadow: 0 4px 12px rgba(46, 204, 113, 0.25); }
.btn-ingreso:hover { filter: brightness(1.06); }

.aviso-error { background: #fee2e2; color: #b91c1c; padding: 16px 20px; border-radius: 12px; display: flex; gap: 10px; align-items: center; }

.stats { display: grid; grid-template-columns: repeat(4, 1fr); gap: 16px; margin-bottom: 16px; }
.stat { background: white; border-radius: 16px; padding: 18px 20px; border: 1px solid #f1f5f9; border-left: 5px solid #cbd5e1; display: flex; flex-direction: column; gap: 2px; }
.stat.verde { border-left-color: #2ecc71; }
.stat.azul { border-left-color: #3498db; }
.stat.morado { border-left-color: #8b5cf6; }
.stat.ambar { border-left-color: #f39c12; }
.stat-label { font-size: 0.72rem; font-weight: 700; color: #94a3b8; text-transform: uppercase; letter-spacing: 0.5px; }
.stat strong { font-size: 1.5rem; color: #1e293b; }
.stat small { color: #64748b; font-size: 0.78rem; }

.metodos { display: grid; grid-template-columns: repeat(4, 1fr); gap: 12px; margin-bottom: 8px; }
.metodo { background: white; border-radius: 14px; padding: 14px 16px; display: flex; align-items: center; gap: 12px; border: 1px solid #f1f5f9; border-bottom: 4px solid #cbd5e1; }
.metodo i { width: 38px; height: 38px; border-radius: 10px; background: #f8fafc; color: #64748b; display: flex; align-items: center; justify-content: center; }
.metodo span { display: block; font-size: 0.68rem; font-weight: 700; color: #94a3b8; text-transform: uppercase; }
.metodo strong { font-size: 1.1rem; color: #1e293b; }
.metodo.efectivo { border-bottom-color: #2ecc71; }
.metodo.tarjeta { border-bottom-color: #3498db; }
.metodo.bizum { border-bottom-color: #f1c40f; }
.metodo.deuda { border-bottom-color: #e74c3c; }
.nota-deuda { margin: 6px 0 20px; font-size: 0.8rem; color: #64748b; }

.tarjeta { background: white; border-radius: 16px; border: 1px solid #f1f5f9; box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04); margin-top: 20px; overflow: hidden; }
.tarjeta h2 { margin: 0; padding: 18px 20px; font-size: 1.05rem; color: #1e293b; border-bottom: 1px solid #f1f5f9; }
.vacio { padding: 32px 20px; text-align: center; color: #94a3b8; line-height: 1.5; }

table { width: 100%; border-collapse: collapse; font-size: 0.9rem; }
th { background: #f8fafc; text-align: left; padding: 12px 20px; font-size: 0.7rem; text-transform: uppercase; letter-spacing: 0.6px; color: #94a3b8; }
td { padding: 13px 20px; border-bottom: 1px solid #f8fafc; color: #475569; }
.der { text-align: right; }
.ingreso { color: #16a34a; font-weight: 700; }
.productos-linea { display: block; margin-top: 2px; color: #e75480; font-size: 0.75rem; }

.pill { padding: 3px 10px; border-radius: 20px; font-size: 0.72rem; font-weight: 700; background: #f1f5f9; color: #64748b; text-transform: capitalize; }
.pill.efectivo { background: #dcfce7; color: #16a34a; }
.pill.tarjeta { background: #dbeafe; color: #2563eb; }
.pill.bizum { background: #fef9c3; color: #a16207; }
.pill.deuda { background: #fee2e2; color: #dc2626; }

.btn-borrar { width: 32px; height: 32px; border: none; border-radius: 8px; background: #fff1f0; color: #ff4d4f; cursor: pointer; }
.btn-borrar:hover { background: #ff4d4f; color: white; }

/* Modales */
.overlay { position: fixed; inset: 0; background: rgba(15, 23, 42, 0.6); backdrop-filter: blur(4px); display: flex; align-items: center; justify-content: center; z-index: 9999; padding: 16px; }
.modal { background: white; border-radius: 22px; width: 100%; max-width: 440px; overflow: hidden; box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.25); }
.modal-pequeno { max-width: 360px; text-align: center; padding: 28px; }
.modal-cab { padding: 22px 24px; background: #f8fafc; border-bottom: 1px solid #e2e8f0; display: flex; justify-content: space-between; align-items: center; }
.modal-cab h3 { margin: 0; font-size: 1.2rem; color: #1e293b; }
.cerrar { background: #f1f5f9; border: none; width: 32px; height: 32px; border-radius: 50%; font-size: 1.2rem; color: #64748b; cursor: pointer; }
.modal-cuerpo { padding: 22px 24px 8px; }
.modal-cuerpo label { display: block; margin: 0 0 6px; font-size: 0.78rem; font-weight: 700; color: #475569; text-transform: uppercase; letter-spacing: 0.4px; }
.modal-cuerpo input, .modal-cuerpo select { width: 100%; box-sizing: border-box; padding: 13px; border: 2px solid #f1f5f9; border-radius: 12px; background: #f8fafc; font-size: 1rem; font-family: inherit; margin-bottom: 16px; outline: none; }
.modal-cuerpo input:focus, .modal-cuerpo select:focus { border-color: #e75480; background: white; }
.fila-dos { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }
.error-form { color: #dc2626; font-size: 0.85rem; margin: -4px 0 12px; }
.modal-pie { padding: 8px 24px 24px; display: flex; flex-direction: column; gap: 10px; }
.modal-pie.fila { flex-direction: row; padding: 0; margin-top: 18px; }
.btn-guardar { padding: 15px; border: none; border-radius: 14px; background: #2ecc71; color: white; font-weight: 800; font-size: 1rem; cursor: pointer; }
.btn-guardar:disabled { background: #cbd5e1; cursor: not-allowed; }
.btn-cancelar { flex: 1; padding: 12px; border: none; border-radius: 12px; background: #f1f5f9; color: #64748b; font-weight: 700; cursor: pointer; }
.btn-peligro { flex: 1; padding: 12px; border: none; border-radius: 12px; background: #ef4444; color: white; font-weight: 700; cursor: pointer; }
.icono-aviso { font-size: 2.6rem; color: #f59e0b; margin-bottom: 8px; }
.modal-pequeno h3 { margin: 0 0 6px; color: #1e293b; }
.modal-pequeno p { margin: 0; color: #64748b; }

.toast { position: fixed; bottom: 26px; right: 26px; z-index: 10000; padding: 14px 20px; border-radius: 12px; color: white; font-weight: 600; display: flex; gap: 10px; align-items: center; box-shadow: 0 6px 20px rgba(0, 0, 0, 0.18); }
.toast.ok { background: #16a34a; }
.toast.error { background: #dc2626; }
.fade-enter-active, .fade-leave-active { transition: opacity 0.3s; }
.fade-enter-from, .fade-leave-to { opacity: 0; }

@media (max-width: 1100px) {
  .stats { grid-template-columns: repeat(2, 1fr); }
}

@media (max-width: 900px) {
  .caja-empleado { padding: 16px 12px; }
  .metodos { grid-template-columns: repeat(2, 1fr); }
  .acciones { width: 100%; }
  .btn-ingreso { flex: 1; justify-content: center; }

  thead { display: none; }
  table, tbody, tr, td { display: block; width: 100%; box-sizing: border-box; }
  tr { padding: 12px 16px; border-bottom: 1px solid #f1f5f9; }
  td { display: flex; justify-content: space-between; align-items: center; gap: 12px; padding: 5px 0; border: none; }
  td[data-label]::before { content: attr(data-label); font-size: 0.68rem; font-weight: 700; text-transform: uppercase; color: #94a3b8; flex-shrink: 0; }
}

@media (max-width: 560px) {
  .stats { grid-template-columns: 1fr; }
}
</style>
