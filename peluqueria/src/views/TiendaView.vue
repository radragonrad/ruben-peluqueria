<template>
  <section class="tienda">
    <div class="tienda-contenedor">
      <div class="cabecera">
        <span class="sobretitulo">PRODUCTOS PROFESIONALES</span>
        <h2>TIENDA</h2>
        <div class="divisor"></div>
        <p class="intro">
          Reserva tus productos y <strong>recógelos y págalos en la tienda hoy mismo</strong>.
          Si no pasas a recogerlos hoy, el pedido se anula solo y los productos vuelven a estar disponibles.
        </p>
      </div>

      <div v-if="cargando" class="estado">
        <div class="spinner"></div>
        <p>Cargando productos...</p>
      </div>

      <div v-else-if="errorCarga" class="estado error">{{ errorCarga }}</div>

      <div v-else-if="!productos.length" class="estado">
        <i class="fas fa-shopping-bag icono-vacio"></i>
        <h3>Ahora mismo no hay productos disponibles</h3>
        <p>Vuelve a visitarnos pronto.</p>
      </div>

      <div v-else class="grid">
        <article
          v-for="p in productos"
          :key="p.id"
          class="producto"
          :class="{ elegido: cantidadDe(p.id) > 0 }"
        >
          <div class="imagen">
            <img v-if="p.imagen" :src="`/uploads/productos/${p.imagen}`" :alt="p.nombre" loading="lazy">
            <i v-else class="fas fa-shopping-bag"></i>
            <span v-if="p.disponible !== null && Number(p.disponible) <= 3" class="quedan">
              ¡Quedan {{ p.disponible }}!
            </span>
          </div>

          <div class="info">
            <h3>{{ p.nombre }}</h3>
            <p v-if="p.descripcion" class="descripcion">{{ p.descripcion }}</p>
            <span class="precio">{{ euros(p.precio) }}</span>
          </div>

          <div class="cantidad">
            <button v-if="cantidadDe(p.id) === 0" class="btn-anadir" @click="cambiar(p, 1)">
              <i class="fas fa-plus"></i> Añadir
            </button>
            <template v-else>
              <button class="btn-cant" @click="cambiar(p, -1)" aria-label="Quitar uno">−</button>
              <span class="cant-valor">{{ cantidadDe(p.id) }}</span>
              <button class="btn-cant" :disabled="cantidadDe(p.id) >= maximoDe(p)" @click="cambiar(p, 1)" aria-label="Añadir uno más">+</button>
            </template>
          </div>
        </article>
      </div>
    </div>

    <!-- Carrito fijo -->
    <transition name="subir">
      <div v-if="lineas.length" class="carrito">
        <div class="carrito-resumen">
          <span class="carrito-titulo"><i class="fas fa-shopping-bag"></i> {{ unidades }} {{ unidades === 1 ? 'producto' : 'productos' }}</span>
          <span class="carrito-total">{{ euros(total) }}</span>
        </div>
        <p v-if="mensaje" class="carrito-error">{{ mensaje }}</p>
        <button v-if="store.state.usuarioLogueado" class="btn-reservar" :disabled="enviando" @click="reservar">
          <template v-if="!enviando">Reservar para recoger en tienda <i class="fas fa-chevron-right"></i></template>
          <template v-else><i class="fas fa-spinner fa-spin"></i> Reservando...</template>
        </button>
        <router-link v-else to="/login" class="btn-reservar btn-login">Inicia sesión para reservar</router-link>
      </div>
    </transition>

    <!-- Confirmación -->
    <div v-if="confirmado" class="overlay" @click.self="cerrarConfirmacion">
      <div class="modal">
        <div class="modal-icono"><i class="fas fa-check"></i></div>
        <h3>¡Pedido reservado!</h3>
        <p class="modal-total">Pedido #{{ confirmado.pedido_id }} · {{ euros(confirmado.total) }}</p>
        <p>
          Pasa hoy por la tienda a recogerlo y pagarlo. Si no lo recoges hoy, se anulará automáticamente.
        </p>
        <p v-if="confirmado.email_enviado" class="modal-nota"><i class="far fa-envelope"></i> Te hemos enviado un correo con los detalles.</p>
        <p v-else class="modal-nota">Puedes ver tu pedido en «Mis reservas».</p>
        <div class="modal-botones">
          <router-link to="/mis-reservas" class="btn-reservar" @click="cerrarConfirmacion">Ver mis reservas</router-link>
          <button class="btn-secundario" @click="cerrarConfirmacion">Seguir mirando</button>
        </div>
      </div>
    </div>
  </section>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue';
import { useStore } from '../store.js';

const store = useStore();
const MAX_POR_PRODUCTO = 5;

const productos = ref([]);
const cargando = ref(true);
const errorCarga = ref('');
const carrito = ref({});          // { [producto_id]: cantidad }
const enviando = ref(false);
const mensaje = ref('');
const confirmado = ref(null);

const euros = (v) => Number(v).toLocaleString('es-ES', { style: 'currency', currency: 'EUR' });
const cantidadDe = (id) => carrito.value[id] || 0;
const maximoDe = (p) => Math.min(MAX_POR_PRODUCTO, p.disponible === null ? MAX_POR_PRODUCTO : Number(p.disponible));

const cargar = async () => {
  try {
    const res = await fetch('/backend/api/get_tienda.php');
    const data = await res.json();
    if (!Array.isArray(data)) throw new Error();
    productos.value = data;
    // Si algún producto ya no está o tiene menos unidades, se ajusta lo que había en el carrito
    const nuevo = {};
    for (const p of data) {
      const c = Math.min(cantidadDe(p.id), maximoDe(p));
      if (c > 0) nuevo[p.id] = c;
    }
    carrito.value = nuevo;
    errorCarga.value = '';
  } catch {
    errorCarga.value = 'No se han podido cargar los productos. Inténtalo de nuevo en unos minutos.';
  } finally {
    cargando.value = false;
  }
};

const cambiar = (p, delta) => {
  mensaje.value = '';
  const nueva = Math.max(0, Math.min(maximoDe(p), cantidadDe(p.id) + delta));
  const copia = { ...carrito.value };
  if (nueva === 0) delete copia[p.id];
  else copia[p.id] = nueva;
  carrito.value = copia;
};

const lineas = computed(() =>
  productos.value
    .filter(p => cantidadDe(p.id) > 0)
    .map(p => ({ id: p.id, cantidad: cantidadDe(p.id), subtotal: cantidadDe(p.id) * Number(p.precio) }))
);
const unidades = computed(() => lineas.value.reduce((s, l) => s + l.cantidad, 0));
const total = computed(() => lineas.value.reduce((s, l) => s + l.subtotal, 0));

const reservar = async () => {
  if (enviando.value || !lineas.value.length) return;
  enviando.value = true;
  mensaje.value = '';
  try {
    const res = await fetch('/backend/api/crear_pedido.php', {
      method: 'POST',
      credentials: 'include',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ productos: lineas.value.map(l => ({ id: l.id, cantidad: l.cantidad })) }),
    });
    const data = await res.json();

    if (res.status === 401) {
      mensaje.value = 'Tu sesión ha caducado. Inicia sesión de nuevo y tu selección seguirá aquí.';
      store.cerrarSesionLimpiar();
      return;
    }
    if (!res.ok || !data.success) {
      mensaje.value = data.message || 'No se ha podido reservar el pedido.';
      await cargar();   // puede que el stock haya cambiado
      return;
    }

    confirmado.value = data;
    carrito.value = {};
    await cargar();
  } catch {
    mensaje.value = 'No se ha podido conectar con el servidor. Inténtalo de nuevo.';
  } finally {
    enviando.value = false;
  }
};

const cerrarConfirmacion = () => { confirmado.value = null; };

onMounted(cargar);
</script>

<style scoped>
.tienda { padding: 60px 20px 140px; min-height: 80vh; }
.tienda-contenedor { max-width: 1100px; margin: 0 auto; }

.cabecera { text-align: center; margin-bottom: 40px; }
.sobretitulo { color: #e75480; font-size: 0.8rem; letter-spacing: 4px; font-weight: 700; }
.cabecera h2 { color: white; letter-spacing: 2px; margin: 6px 0 0; font-size: 2.2rem; }
.divisor { width: 50px; height: 2px; background: #e75480; margin: 15px auto; }
.intro { color: #aaa; max-width: 620px; margin: 0 auto; line-height: 1.6; font-size: 0.95rem; }
.intro strong { color: #e75480; font-weight: 600; }

.estado { text-align: center; color: #bbb; padding: 50px 20px; background: #111; border: 1px solid #222; border-radius: 20px; }
.estado.error { color: #ff6b6b; }
.estado h3 { color: white; margin: 10px 0 4px; }
.icono-vacio { font-size: 3rem; color: #333; }
.spinner { width: 34px; height: 34px; border: 3px solid #333; border-top-color: #e75480; border-radius: 50%; margin: 0 auto 14px; animation: giro 0.9s linear infinite; }
@keyframes giro { to { transform: rotate(360deg); } }

.grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(250px, 1fr)); gap: 24px; }

.producto { background: #111; border: 1px solid #222; border-radius: 20px; overflow: hidden; display: flex; flex-direction: column; transition: 0.3s; }
.producto:hover { border-color: #e75480; transform: translateY(-4px); }
.producto.elegido { border-color: #e75480; box-shadow: 0 8px 24px rgba(231, 84, 128, 0.18); }

.imagen { position: relative; height: 210px; background: #1a1a1a; display: flex; align-items: center; justify-content: center; color: #e75480; font-size: 2.6rem; }
.imagen img { width: 100%; height: 100%; object-fit: cover; }
.quedan { position: absolute; top: 10px; left: 10px; background: #f59e0b; color: #1a1a1a; font-size: 0.72rem; font-weight: 800; padding: 4px 10px; border-radius: 20px; }

.info { padding: 16px 18px 6px; flex: 1; display: flex; flex-direction: column; gap: 6px; }
.info h3 { margin: 0; color: white; font-size: 1.05rem; line-height: 1.3; }
.descripcion { margin: 0; color: #888; font-size: 0.85rem; line-height: 1.45; display: -webkit-box; -webkit-line-clamp: 3; -webkit-box-orient: vertical; overflow: hidden; }
.precio { color: #e75480; font-weight: 800; font-size: 1.3rem; margin-top: 4px; }

.cantidad { display: flex; align-items: center; justify-content: center; gap: 16px; padding: 12px 18px 18px; }
.btn-anadir { width: 100%; background: transparent; color: #e75480; border: 1px solid #e75480; border-radius: 50px; padding: 11px; font-weight: 700; cursor: pointer; transition: 0.2s; }
.btn-anadir:hover { background: #e75480; color: white; }
.btn-cant { width: 40px; height: 40px; border-radius: 50%; border: 1px solid #444; background: #1a1a1a; color: white; font-size: 1.2rem; cursor: pointer; line-height: 1; }
.btn-cant:hover:not(:disabled) { background: #e75480; border-color: #e75480; }
.btn-cant:disabled { opacity: 0.35; cursor: not-allowed; }
.cant-valor { min-width: 26px; text-align: center; color: white; font-weight: 800; font-size: 1.15rem; }

/* Carrito fijo */
.carrito { position: fixed; left: 0; right: 0; bottom: 0; z-index: 1500; background: #0d0d0d; border-top: 1px solid #e75480; box-shadow: 0 -10px 30px rgba(0, 0, 0, 0.6); padding: 14px 20px calc(14px + env(safe-area-inset-bottom)); display: flex; align-items: center; justify-content: center; gap: 20px; flex-wrap: wrap; }
.carrito-resumen { display: flex; flex-direction: column; }
.carrito-titulo { color: #aaa; font-size: 0.85rem; }
.carrito-titulo i { color: #e75480; margin-right: 6px; }
.carrito-total { color: white; font-weight: 800; font-size: 1.4rem; }
.carrito-error { flex-basis: 100%; margin: 0; text-align: center; color: #ff6b6b; font-size: 0.85rem; order: 3; }
.btn-reservar { display: inline-flex; align-items: center; justify-content: center; gap: 10px; background: #e75480; color: white; border: none; border-radius: 50px; padding: 14px 30px; font-weight: 800; font-size: 0.95rem; cursor: pointer; text-decoration: none; transition: 0.3s; }
.btn-reservar:hover:not(:disabled) { transform: scale(1.03); background: #d43f6d; color: white; }
.btn-reservar:disabled { background: #555; cursor: not-allowed; }
.btn-login { background: transparent; border: 1px solid #e75480; color: #e75480; }
.btn-login:hover { background: #e75480 !important; }
.subir-enter-active, .subir-leave-active { transition: transform 0.3s ease, opacity 0.3s; }
.subir-enter-from, .subir-leave-to { transform: translateY(100%); opacity: 0; }

/* Confirmación */
.overlay { position: fixed; inset: 0; background: rgba(0, 0, 0, 0.85); backdrop-filter: blur(5px); display: flex; align-items: center; justify-content: center; z-index: 9999; padding: 16px; }
.modal { background: #1a1a1a; border: 1px solid #333; border-radius: 25px; padding: 36px 30px; width: 100%; max-width: 420px; text-align: center; box-shadow: 0 20px 40px rgba(0, 0, 0, 0.5); }
.modal-icono { width: 70px; height: 70px; margin: 0 auto 18px; border-radius: 50%; background: rgba(76, 175, 80, 0.12); color: #4caf50; display: flex; align-items: center; justify-content: center; font-size: 1.8rem; }
.modal h3 { color: white; margin: 0 0 6px; font-size: 1.5rem; }
.modal p { color: #aaa; line-height: 1.5; margin: 10px 0; font-size: 0.95rem; }
.modal .modal-total { color: #e75480; font-weight: 800; font-size: 1.1rem; margin-top: 4px; }
.modal .modal-nota { font-size: 0.85rem; color: #888; }
.modal-botones { display: flex; flex-direction: column; gap: 10px; margin-top: 22px; }
.btn-secundario { background: transparent; border: 1px solid #444; color: white; border-radius: 50px; padding: 12px; font-weight: 700; cursor: pointer; }
.btn-secundario:hover { background: #333; }

@media (max-width: 560px) {
  .tienda { padding: 40px 14px 160px; }
  .cabecera h2 { font-size: 1.8rem; }
  .grid { grid-template-columns: 1fr 1fr; gap: 12px; }
  .imagen { height: 140px; }
  .info { padding: 12px 12px 4px; }
  .info h3 { font-size: 0.92rem; }
  .precio { font-size: 1.1rem; }
  .cantidad { padding: 8px 12px 14px; gap: 10px; }
  .btn-cant { width: 36px; height: 36px; }
  .carrito { gap: 12px; padding-left: 14px; padding-right: 14px; }
  .btn-reservar { padding: 13px 20px; font-size: 0.85rem; }
}
</style>
