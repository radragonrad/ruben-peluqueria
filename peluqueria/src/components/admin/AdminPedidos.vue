<template>
  <div class="pedidos-view">
    <header class="cabecera">
      <div>
        <div class="migas">
          <span>Panel de Control</span> <i class="fas fa-chevron-right"></i> <span class="actual">Pedidos</span>
        </div>
        <div class="titulo">
          <h1>Pedidos de la tienda</h1>
          <span v-if="contadorPendientes > 0" class="badge-pendientes">{{ contadorPendientes }} pendiente{{ contadorPendientes === 1 ? '' : 's' }}</span>
        </div>
        <p class="ayuda">Los clientes reservan desde la web y recogen y pagan aquí. Un pedido caduca al acabar el día si no se recoge.</p>
      </div>
      <button class="btn-refrescar" @click="cargar" :disabled="cargando" title="Actualizar">
        <i class="fas fa-sync-alt" :class="{ 'fa-spin': cargando }"></i>
      </button>
    </header>

    <div class="pestanas">
      <button
        v-for="t in pestanas"
        :key="t.valor"
        :class="{ activa: estado === t.valor }"
        @click="cambiarEstado(t.valor)"
      >{{ t.etiqueta }}</button>
    </div>

    <div v-if="error" class="aviso error"><i class="fas fa-exclamation-circle"></i> {{ error }}</div>
    <div v-else-if="cargando && !pedidos.length" class="aviso"><i class="fas fa-spinner fa-spin"></i> Cargando...</div>
    <div v-else-if="!pedidos.length" class="aviso vacio">
      <i class="fas fa-box-open"></i>
      <p>{{ estado === 'PENDIENTE' ? 'No hay pedidos pendientes de recoger.' : 'No hay pedidos en esta lista.' }}</p>
    </div>

    <div v-else class="lista">
      <article v-for="p in pedidos" :key="p.id" class="pedido" :class="clase(p.estado)">
        <div class="pedido-cab">
          <div>
            <span class="num">Pedido #{{ p.id }}</span>
            <span class="hora">{{ fechaHora(p.created_at) }}</span>
          </div>
          <span class="estado" :class="clase(p.estado)">{{ textoEstado(p.estado) }}</span>
        </div>

        <div class="pedido-cuerpo">
          <div class="cliente">
            <strong>{{ p.cliente_nombre }}</strong>
            <a v-if="p.cliente_telefono" :href="`tel:${p.cliente_telefono}`"><i class="fas fa-phone-alt"></i> {{ p.cliente_telefono }}</a>
            <a :href="`mailto:${p.cliente_email}`"><i class="far fa-envelope"></i> {{ p.cliente_email }}</a>
          </div>

          <ul class="lineas">
            <li v-for="l in p.productos" :key="l.nombre">
              <span>{{ l.nombre }} <small>× {{ l.cantidad }}</small></span>
              <span>{{ euro(l.cantidad * l.precio_unitario) }}</span>
            </li>
          </ul>

          <div class="total">
            <span>{{ p.estado === 'ENTREGADO' ? 'Cobrado' : 'A cobrar' }}</span>
            <strong>{{ euro(p.total) }}</strong>
          </div>

          <p v-if="p.estado === 'ENTREGADO'" class="nota">
            <i class="fas fa-check-circle"></i>
            Entregado el {{ fechaHora(p.entregado_en) }} · {{ nombreMetodo(p.metodo_pago) }}<template v-if="p.entregado_por_nombre"> · por {{ p.entregado_por_nombre.trim() }}</template>
          </p>
          <p v-else-if="p.estado === 'CANCELADO'" class="nota">
            Cancelado {{ p.cancelado_por === 'cliente' ? 'por el cliente' : 'por la tienda' }}
          </p>
        </div>

        <div v-if="p.estado === 'PENDIENTE'" class="pedido-pie">
          <button class="btn-cobrar" @click="abrirCobro(p)"><i class="fas fa-hand-holding-usd"></i> Entregar y cobrar</button>
          <button class="btn-cancelar" @click="pedirCancelacion(p)">Cancelar</button>
        </div>
      </article>
    </div>

    <!-- Entregar y cobrar -->
    <div v-if="cobro" class="overlay" @click.self="cobro = null">
      <div class="modal">
        <h3>Entregar y cobrar</h3>
        <p class="modal-sub">Pedido #{{ cobro.id }} · {{ cobro.cliente_nombre }}</p>
        <p class="modal-total">{{ euro(cobro.total) }}</p>
        <div class="metodos">
          <button
            v-for="m in metodos"
            :key="m.valor"
            class="metodo"
            :class="{ activo: metodoElegido === m.valor }"
            @click="metodoElegido = m.valor"
          >
            <i :class="m.icono"></i>
            <span>{{ m.etiqueta }}</span>
          </button>
        </div>
        <p v-if="errorModal" class="error-modal">{{ errorModal }}</p>
        <div class="modal-botones">
          <button class="btn-confirmar" :disabled="procesando" @click="entregar">
            {{ procesando ? 'Guardando...' : 'Confirmar cobro' }}
          </button>
          <button class="btn-volver" @click="cobro = null">Volver</button>
        </div>
      </div>
    </div>

    <!-- Confirmar cancelación -->
    <div v-if="aCancelar" class="overlay" @click.self="aCancelar = null">
      <div class="modal modal-pequeno">
        <div class="icono-aviso"><i class="fas fa-exclamation-triangle"></i></div>
        <h3>¿Cancelar el pedido?</h3>
        <p>Pedido #{{ aCancelar.id }} de {{ aCancelar.cliente_nombre }}. Los productos volverán a estar disponibles.</p>
        <div class="modal-botones fila">
          <button class="btn-volver" @click="aCancelar = null">No, mantener</button>
          <button class="btn-peligro" :disabled="procesando" @click="cancelar">Sí, cancelar</button>
        </div>
      </div>
    </div>

    <Transition name="fade">
      <div v-if="toast.msg" class="toast" :class="toast.tipo">
        <i :class="toast.tipo === 'ok' ? 'fas fa-check-circle' : 'fas fa-exclamation-circle'"></i> {{ toast.msg }}
      </div>
    </Transition>
  </div>
</template>

<script setup>
import { ref, onMounted, onBeforeUnmount } from 'vue';

const emit = defineEmits(['pedidos-actualizados']);

const pedidos = ref([]);
const estado = ref('PENDIENTE');
const cargando = ref(false);
const error = ref('');
const contadorPendientes = ref(0);

const cobro = ref(null);
const metodoElegido = ref('efectivo');
const aCancelar = ref(null);
const procesando = ref(false);
const errorModal = ref('');
const toast = ref({ msg: '', tipo: 'ok' });
let toastTimer = null;
let refresco = null;

const pestanas = [
  { valor: 'PENDIENTE', etiqueta: 'Pendientes' },
  { valor: 'ENTREGADO', etiqueta: 'Entregados' },
  { valor: 'CANCELADO', etiqueta: 'Cancelados' },
  { valor: 'CADUCADO', etiqueta: 'Caducados' },
  { valor: 'TODOS', etiqueta: 'Todos' },
];
const metodos = [
  { valor: 'efectivo', etiqueta: 'Efectivo', icono: 'fas fa-money-bill-wave' },
  { valor: 'tarjeta', etiqueta: 'Tarjeta', icono: 'fas fa-credit-card' },
  { valor: 'bizum', etiqueta: 'Bizum', icono: 'fas fa-mobile-alt' },
];

const euro = (v) => Number(v || 0).toLocaleString('es-ES', { style: 'currency', currency: 'EUR' });
const fechaHora = (f) => {
  if (!f) return '';
  return new Date(String(f).replace(' ', 'T')).toLocaleString('es-ES', { day: '2-digit', month: 'short', hour: '2-digit', minute: '2-digit' });
};
const nombreMetodo = (m) => ({ efectivo: 'Efectivo', tarjeta: 'Tarjeta', bizum: 'Bizum' })[String(m || '').toLowerCase()] || (m || '—');
const textoEstado = (e) => ({ PENDIENTE: 'Pendiente', ENTREGADO: 'Entregado', CANCELADO: 'Cancelado', CADUCADO: 'Caducado' })[e] || e;
const clase = (e) => e.toLowerCase();

const avisar = (msg, tipo = 'ok') => {
  if (toastTimer) clearTimeout(toastTimer);
  toast.value = { msg, tipo };
  toastTimer = setTimeout(() => { toast.value.msg = ''; }, 3500);
};

const cargarContador = async () => {
  try {
    const res = await fetch('/backend/api/gestion_pedidos.php?contador=1', { credentials: 'include' });
    const data = await res.json();
    contadorPendientes.value = Number(data.pendientes) || 0;
  } catch { /* el contador es solo un aviso */ }
  emit('pedidos-actualizados');
};

const cargar = async () => {
  cargando.value = true;
  try {
    const res = await fetch(`/backend/api/gestion_pedidos.php?estado=${estado.value}`, { credentials: 'include' });
    const data = await res.json();
    if (!res.ok || !Array.isArray(data)) throw new Error(data.message || 'No se pudieron cargar los pedidos.');
    pedidos.value = data;
    error.value = '';
    await cargarContador();
  } catch (e) {
    error.value = e.message;
  } finally {
    cargando.value = false;
  }
};

const cambiarEstado = (valor) => {
  estado.value = valor;
  pedidos.value = [];
  cargar();
};

const abrirCobro = (p) => {
  cobro.value = p;
  metodoElegido.value = 'efectivo';
  errorModal.value = '';
};

const enviar = async (cuerpo) => {
  const res = await fetch('/backend/api/gestion_pedidos.php', {
    method: 'POST',
    credentials: 'include',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(cuerpo),
  });
  const data = await res.json();
  if (!res.ok || data.success === false) throw new Error(data.message || 'No se pudo completar la acción.');
  return data;
};

const entregar = async () => {
  if (procesando.value || !cobro.value) return;
  procesando.value = true;
  errorModal.value = '';
  try {
    const data = await enviar({ accion: 'entregar', id: cobro.value.id, metodo_pago: metodoElegido.value });
    cobro.value = null;
    avisar(data.message || 'Pedido entregado y cobrado.');
    await cargar();
  } catch (e) {
    errorModal.value = e.message;
    await cargar();   // puede que ya no esté pendiente (caducó o lo gestionó otra persona)
  } finally {
    procesando.value = false;
  }
};

const pedirCancelacion = (p) => { aCancelar.value = p; };

const cancelar = async () => {
  if (procesando.value || !aCancelar.value) return;
  procesando.value = true;
  try {
    const data = await enviar({ accion: 'cancelar', id: aCancelar.value.id });
    aCancelar.value = null;
    avisar(data.message || 'Pedido cancelado.');
    await cargar();
  } catch (e) {
    aCancelar.value = null;
    avisar(e.message, 'error');
    await cargar();
  } finally {
    procesando.value = false;
  }
};

onMounted(() => {
  cargar();
  refresco = setInterval(cargar, 30000);   // los pedidos nuevos aparecen solos
});
onBeforeUnmount(() => { if (refresco) clearInterval(refresco); });
</script>

<style scoped>
.pedidos-view { padding: 20px 32px; background: #f8fafc; min-height: 100vh; box-sizing: border-box; }

.cabecera { display: flex; justify-content: space-between; align-items: flex-start; gap: 16px; margin-bottom: 22px; flex-wrap: wrap; }
.migas { display: flex; align-items: center; gap: 8px; font-size: 0.8rem; color: #999; text-transform: uppercase; margin-bottom: 8px; }
.migas .actual { color: #e75480; font-weight: 600; }
.titulo { display: flex; align-items: center; gap: 14px; flex-wrap: wrap; }
.titulo h1 { margin: 0; font-size: 1.8rem; color: #2c3e50; font-weight: 800; }
.badge-pendientes { background: #e75480; color: white; padding: 4px 14px; border-radius: 20px; font-size: 0.78rem; font-weight: 700; }
.ayuda { margin: 6px 0 0; color: #64748b; font-size: 0.88rem; max-width: 640px; }
.btn-refrescar { width: 42px; height: 42px; border-radius: 12px; border: 1px solid #e2e8f0; background: white; color: #64748b; cursor: pointer; }
.btn-refrescar:hover:not(:disabled) { color: #e75480; border-color: #e75480; }

.pestanas { display: flex; gap: 6px; background: #e2e8f0; padding: 4px; border-radius: 12px; width: fit-content; max-width: 100%; overflow-x: auto; margin-bottom: 20px; }
.pestanas button { padding: 8px 16px; border: none; border-radius: 10px; background: transparent; color: #64748b; font-weight: 600; font-size: 0.85rem; cursor: pointer; white-space: nowrap; }
.pestanas button.activa { background: white; color: #e75480; box-shadow: 0 4px 10px rgba(0, 0, 0, 0.05); }

.aviso { background: white; border: 1px dashed #e2e8f0; border-radius: 16px; padding: 40px 20px; text-align: center; color: #94a3b8; }
.aviso.error { color: #b91c1c; background: #fee2e2; border-style: solid; border-color: #fecaca; }
.aviso.vacio i { font-size: 2.2rem; display: block; margin-bottom: 8px; }
.aviso p { margin: 0; }

.lista { display: grid; grid-template-columns: repeat(auto-fill, minmax(340px, 1fr)); gap: 18px; }
.pedido { background: white; border-radius: 16px; border: 1px solid #f1f5f9; border-left: 5px solid #cbd5e1; box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04); display: flex; flex-direction: column; overflow: hidden; }
.pedido.pendiente { border-left-color: #f39c12; }
.pedido.entregado { border-left-color: #2ecc71; }
.pedido.cancelado, .pedido.caducado { border-left-color: #e74c3c; opacity: 0.8; }

.pedido-cab { display: flex; justify-content: space-between; align-items: center; padding: 14px 18px; border-bottom: 1px solid #f1f5f9; }
.num { font-weight: 800; color: #1e293b; margin-right: 10px; }
.hora { color: #94a3b8; font-size: 0.8rem; }
.estado { font-size: 0.7rem; font-weight: 800; text-transform: uppercase; padding: 4px 10px; border-radius: 20px; background: #f1f5f9; color: #64748b; }
.estado.pendiente { background: #fef3c7; color: #d97706; }
.estado.entregado { background: #dcfce7; color: #16a34a; }
.estado.cancelado, .estado.caducado { background: #fee2e2; color: #dc2626; }

.pedido-cuerpo { padding: 14px 18px; display: flex; flex-direction: column; gap: 12px; flex: 1; }
.cliente { display: flex; flex-direction: column; gap: 2px; font-size: 0.85rem; }
.cliente strong { color: #1e293b; font-size: 1rem; }
.cliente a { color: #64748b; text-decoration: none; }
.cliente a:hover { color: #e75480; }
.cliente i { width: 16px; color: #e75480; }

.lineas { list-style: none; margin: 0; padding: 10px 12px; background: #f8fafc; border-radius: 10px; display: flex; flex-direction: column; gap: 6px; }
.lineas li { display: flex; justify-content: space-between; gap: 10px; font-size: 0.9rem; color: #334155; }
.lineas small { color: #94a3b8; }
.lineas li span:last-child { font-weight: 700; white-space: nowrap; }

.total { display: flex; justify-content: space-between; align-items: baseline; }
.total span { font-size: 0.75rem; font-weight: 700; color: #94a3b8; text-transform: uppercase; }
.total strong { font-size: 1.4rem; color: #1e293b; }
.nota { margin: 0; font-size: 0.8rem; color: #64748b; }
.nota i { color: #16a34a; margin-right: 4px; }

.pedido-pie { display: flex; gap: 10px; padding: 14px 18px; border-top: 1px solid #f1f5f9; }
.btn-cobrar { flex: 1; padding: 12px; border: none; border-radius: 12px; background: #2ecc71; color: white; font-weight: 700; cursor: pointer; display: inline-flex; align-items: center; justify-content: center; gap: 8px; }
.btn-cobrar:hover { filter: brightness(1.07); }
.btn-cancelar { padding: 12px 18px; border: 1px solid #e2e8f0; border-radius: 12px; background: white; color: #ef4444; font-weight: 700; cursor: pointer; }
.btn-cancelar:hover { background: #fff1f0; }

/* Modales */
.overlay { position: fixed; inset: 0; background: rgba(15, 23, 42, 0.6); backdrop-filter: blur(4px); display: flex; align-items: center; justify-content: center; z-index: 9999; padding: 16px; }
.modal { background: white; border-radius: 22px; width: 100%; max-width: 420px; padding: 28px; text-align: center; box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.25); }
.modal-pequeno { max-width: 360px; }
.modal h3 { margin: 0 0 4px; font-size: 1.3rem; color: #1e293b; }
.modal-sub { margin: 0; color: #64748b; font-size: 0.9rem; }
.modal-total { font-size: 2.2rem; font-weight: 800; color: #1e293b; margin: 14px 0; }
.modal p { color: #64748b; }
.metodos { display: grid; grid-template-columns: repeat(3, 1fr); gap: 10px; margin-bottom: 14px; }
.metodo { padding: 14px 6px; border: 2px solid #f1f5f9; border-radius: 14px; background: white; cursor: pointer; display: flex; flex-direction: column; align-items: center; gap: 6px; color: #64748b; font-weight: 600; font-size: 0.85rem; }
.metodo i { font-size: 1.3rem; }
.metodo.activo { border-color: #e75480; color: #e75480; background: #fff5f8; }
.error-modal { color: #dc2626; font-size: 0.85rem; margin: 0 0 10px; }
.modal-botones { display: flex; flex-direction: column; gap: 10px; margin-top: 6px; }
.modal-botones.fila { flex-direction: row; margin-top: 18px; }
.btn-confirmar { padding: 14px; border: none; border-radius: 14px; background: #2ecc71; color: white; font-weight: 800; font-size: 1rem; cursor: pointer; }
.btn-confirmar:disabled { background: #cbd5e1; cursor: not-allowed; }
.btn-volver { flex: 1; padding: 12px; border: none; border-radius: 12px; background: #f1f5f9; color: #64748b; font-weight: 700; cursor: pointer; }
.btn-peligro { flex: 1; padding: 12px; border: none; border-radius: 12px; background: #ef4444; color: white; font-weight: 700; cursor: pointer; }
.icono-aviso { font-size: 2.6rem; color: #f59e0b; margin-bottom: 6px; }

.toast { position: fixed; bottom: 26px; right: 26px; z-index: 10000; padding: 14px 20px; border-radius: 12px; color: white; font-weight: 600; display: flex; gap: 10px; align-items: center; box-shadow: 0 6px 20px rgba(0, 0, 0, 0.18); }
.toast.ok { background: #16a34a; }
.toast.error { background: #dc2626; }
.fade-enter-active, .fade-leave-active { transition: opacity 0.3s; }
.fade-enter-from, .fade-leave-to { opacity: 0; }

@media (max-width: 700px) {
  .pedidos-view { padding: 16px 12px; }
  .lista { grid-template-columns: 1fr; }
  .titulo h1 { font-size: 1.4rem; }
}
</style>
