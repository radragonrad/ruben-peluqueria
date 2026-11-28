<template>
  <div class="productos-view">
    <header class="section-header">
      <div class="header-left">
        <div class="breadcrumb">
          <span>Panel de Control</span>
          <i class="fas fa-chevron-right"></i>
          <span class="current">Productos</span>
        </div>
        <div class="title-container">
          <h1>Productos adicionales</h1>
          <span class="badge-count">{{ productosFiltrados.length }} productos</span>
        </div>
      </div>

      <div class="header-actions">
        <div class="filters">
          <div class="search-box">
            <i class="fas fa-search"></i>
            <input type="text" v-model="search" placeholder="Buscar producto..." @input="currentPage = 1">
          </div>
          <select v-model="statusFilter" class="status-select" @change="currentPage = 1">
            <option value="all">Todos los estados</option>
            <option value="1">Activos</option>
            <option value="0">Desactivados</option>
          </select>
        </div>

        <button @click="abrirFormulario()" class="btn-nuevo">
          <i class="fas fa-plus-circle"></i> Añadir Nuevo
        </button>
      </div>
    </header>

    <transition name="slide">
      <div v-if="mostrarForm" class="form-card">
        <h3>{{ form.id ? 'Editar Producto' : 'Nuevo Producto' }}</h3>

        <div class="form-grid">
          <div class="input-group">
            <label>Nombre</label>
            <input type="text" v-model="form.nombre" placeholder="Ej: Cera mate" maxlength="100" autocomplete="off">
          </div>
          <div class="input-group">
            <label>Precio en la web (€)</label>
            <input type="number" v-model="form.precio_web" min="0" step="0.01" placeholder="Opcional">
            <small class="ayuda">Precio de venta habitual. Se muestra tachado al cliente si es mayor que el de reserva.</small>
          </div>
          <div class="input-group">
            <label>Precio en reserva (€)</label>
            <input type="number" v-model="form.precio" min="0" step="0.01" placeholder="0.00">
            <small class="ayuda">Lo que paga el cliente al añadirlo a su cita. Es el que cuenta en caja.</small>
          </div>
          <div class="input-group full-width">
            <label class="check-tienda" :class="{ 'check-desactivado': !tienePrecioWebForm }">
              <input type="checkbox" v-model="form.en_tienda" :true-value="1" :false-value="0">
              <span>
                <strong>Mostrar en la tienda de la web</strong>
                <small>Los clientes podrán reservarlo para recogerlo y pagarlo en el local, al precio de la web.</small>
              </span>
            </label>
            <small v-if="form.en_tienda && !tienePrecioWebForm" class="aviso-tienda">
              <i class="fas fa-exclamation-triangle"></i> Para salir en la tienda hay que poner el precio en la web.
            </small>
          </div>

          <div v-if="ahorro > 0" class="input-group full-width">
            <span class="aviso-ahorro">
              <i class="fas fa-tag"></i>
              El cliente verá un ahorro de <strong>{{ formatEuro(ahorro) }}</strong> reservándolo con su cita.
            </span>
          </div>
          <div class="input-group">
            <label>Stock</label>
            <input type="number" v-model="form.stock" min="0" step="1" placeholder="Vacío = ilimitado">
            <small class="ayuda">Déjalo vacío si no quieres controlar las unidades.</small>
          </div>
          <div class="input-group">
            <label>Imagen</label>
            <div class="file-input-wrapper">
              <input type="file" accept="image/*" id="producto-imagen" @change="elegirImagen">
              <label for="producto-imagen" class="file-custom">
                <i class="fas fa-camera"></i> {{ imagenNueva ? imagenNueva.name : 'Seleccionar imagen' }}
              </label>
            </div>
          </div>
          <div class="input-group full-width">
            <label>Descripción</label>
            <textarea v-model="form.descripcion" rows="2" placeholder="Breve descripción que verá el cliente..."></textarea>
          </div>

          <div class="input-group full-width">
            <label>Servicios relacionados</label>
            <div class="chips-servicios">
              <button
                v-for="s in opcionesServicios"
                :key="s"
                type="button"
                class="chip-servicio"
                :class="{ activo: form.servicios_relacionados.includes(s) }"
                @click="toggleServicio(s)"
              >{{ s }}</button>
              <span v-if="!opcionesServicios.length" class="ayuda">No hay servicios disponibles todavía.</span>
            </div>
            <small class="ayuda">
              Este producto se ofrecerá en primer lugar a quien reserve alguno de estos servicios.
              Si no marcas ninguno, solo saldrá como sugerencia extra.
            </small>
          </div>

          <div v-if="previsualizacion" class="input-group full-width">
            <label>Vista previa</label>
            <img :src="previsualizacion" class="preview-img" alt="Vista previa del producto">
          </div>

          <div class="form-actions">
            <button @click="guardarProducto" class="btn-save" :disabled="formularioInvalido || guardando">
              <i :class="guardando ? 'fas fa-spinner fa-spin' : 'fas fa-check-circle'"></i>
              {{ guardando ? 'Guardando...' : 'Guardar' }}
            </button>
            <button @click="mostrarForm = false" class="btn-cancel">Cancelar</button>
          </div>
        </div>
      </div>
    </transition>

    <div class="table-card">
      <div v-if="cargando" class="estado-vacio"><i class="fas fa-spinner fa-spin"></i> Cargando...</div>
      <div v-else-if="error" class="estado-vacio error"><i class="fas fa-exclamation-circle"></i> {{ error }}</div>
      <div v-else-if="!productos.length" class="estado-vacio">
        <i class="fas fa-shopping-bag"></i>
        <p>Todavía no hay productos. Añade el primero con «Añadir Nuevo».</p>
      </div>

      <table v-else class="custom-table">
        <thead>
          <tr>
            <th>ID</th>
            <th>Producto</th>
            <th>Precios</th>
            <th>Stock</th>
            <th>Ofertas</th>
            <th>Estado</th>
            <th class="text-right">Acciones</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="p in productosPaginados" :key="p.id" :class="{ 'producto-desactivado': Number(p.activo) === 0 }">
            <td data-label="ID" class="id-cell">#{{ p.id }}</td>
            <td data-label="Producto">
              <div class="producto-cell">
                <img v-if="p.imagen" :src="`/uploads/productos/${p.imagen}`" class="producto-thumb" :alt="p.nombre">
                <div v-else class="producto-thumb placeholder"><i class="fas fa-shopping-bag"></i></div>
                <div class="text-wrapper">
                  <span class="producto-nombre">{{ p.nombre }}</span>
                  <span v-if="Number(p.en_tienda) === 1" class="tag-tienda"><i class="fas fa-store"></i> En la tienda</span>
                  <span v-if="p.descripcion" class="producto-desc">{{ p.descripcion.length > 50 ? p.descripcion.substring(0, 50) + '…' : p.descripcion }}</span>
                  <div v-if="p.servicios_relacionados?.length" class="tags-relacion">
                    <span v-for="s in p.servicios_relacionados" :key="s" class="tag-relacion">{{ s }}</span>
                  </div>
                </div>
              </div>
            </td>
            <td data-label="Precios">
              <div class="precios-cell">
                <span class="precio-linea">
                  <small>Reserva</small>
                  <span class="producto-precio">{{ formatEuro(p.precio) }}</span>
                </span>
                <span v-if="tienePrecioWeb(p)" class="precio-linea">
                  <small>Web</small>
                  <span class="precio-web">{{ formatEuro(p.precio_web) }}</span>
                </span>
              </div>
            </td>
            <td data-label="Stock">
              <span v-if="p.stock === null" class="stock-tag stock-ilimitado">Ilimitado</span>
              <span v-else-if="Number(p.stock) === 0" class="stock-tag stock-agotado">Agotado</span>
              <span v-else-if="Number(p.stock) <= 3" class="stock-tag stock-bajo">{{ p.stock }} uds.</span>
              <span v-else class="stock-tag">{{ p.stock }} uds.</span>
            </td>
            <td data-label="Ofertas">
              <span class="ofertas-texto">
                Ofrecido <strong>{{ Number(p.veces_ofrecido) || 0 }}</strong>
                · Elegido <strong>{{ Number(p.veces_contratado) || 0 }}</strong>
              </span>
            </td>
            <td data-label="Estado">
              <label class="switch">
                <input type="checkbox" :checked="Number(p.activo) === 1" @change="toggleEstado(p)">
                <span class="slider"></span>
              </label>
            </td>
            <td data-label="Acciones" class="actions text-right">
              <button @click="abrirFormulario(p)" class="btn-icon edit" title="Editar"><i class="fas fa-edit"></i></button>
            </td>
          </tr>
        </tbody>
      </table>

      <div class="pagination" v-if="totalPages > 1">
        <button :disabled="currentPage === 1" @click="currentPage--" class="btn-page">Anterior</button>
        <span class="page-info">Página {{ currentPage }} de {{ totalPages }}</span>
        <button :disabled="currentPage === totalPages" @click="currentPage++" class="btn-page">Siguiente</button>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, onBeforeUnmount } from 'vue';

const productos = ref([]);
const cargando = ref(true);
const error = ref(null);
const search = ref('');
const statusFilter = ref('all');
const mostrarForm = ref(false);
const guardando = ref(false);
const currentPage = ref(1);
const itemsPerPage = 8;

const formVacio = () => ({ id: null, nombre: '', descripcion: '', precio: '', precio_web: '', stock: '', imagen: null, activo: 1, en_tienda: 0, servicios_relacionados: [] });

// Nombres de servicio (sin repetir entre peluqueros) para relacionar el producto
const nombresServicios = ref([]);
const cargarNombresServicios = async () => {
  try {
    const res = await fetch('/backend/api/get_servicios.php');
    const data = await res.json();
    if (!Array.isArray(data)) return;
    const unicos = new Map();
    data.forEach(s => { if (s.nombre && !unicos.has(s.nombre.toLowerCase())) unicos.set(s.nombre.toLowerCase(), s.nombre); });
    nombresServicios.value = [...unicos.values()].sort((a, b) => a.localeCompare(b, 'es'));
  } catch (e) {
    console.error('Error cargando servicios:', e);
  }
};
const form = ref(formVacio());
const imagenNueva = ref(null);
const urlTemporal = ref(null);

const formatEuro = (v) => Number(v).toLocaleString('es-ES', { style: 'currency', currency: 'EUR' });
const tienePrecioWeb = (p) => p.precio_web !== null && p.precio_web !== undefined && p.precio_web !== '';

// Ahorro que verá el cliente: precio web menos precio en reserva (solo si el de la web es mayor)
const ahorro = computed(() => {
  const web = Number(form.value.precio_web);
  const reserva = Number(form.value.precio);
  if (form.value.precio_web === '' || form.value.precio === '' || isNaN(web) || isNaN(reserva)) return 0;
  return web > reserva ? web - reserva : 0;
});

const cargarProductos = async () => {
  cargando.value = true;
  error.value = null;
  try {
    const res = await fetch('/backend/api/gestion_productos.php', { credentials: 'include' });
    const data = await res.json();
    if (!res.ok || !Array.isArray(data)) throw new Error(data.error || data.message || 'No se pudieron cargar los productos');
    productos.value = data;
  } catch (e) {
    error.value = e.message;
  } finally {
    cargando.value = false;
  }
};

const productosFiltrados = computed(() => {
  const q = search.value.toLowerCase();
  return productos.value.filter(p => {
    const coincide = p.nombre.toLowerCase().includes(q) || (p.descripcion || '').toLowerCase().includes(q);
    const estado = statusFilter.value === 'all' || Number(p.activo) === Number(statusFilter.value);
    return coincide && estado;
  });
});

const totalPages = computed(() => Math.ceil(productosFiltrados.value.length / itemsPerPage));
const productosPaginados = computed(() => {
  const start = (currentPage.value - 1) * itemsPerPage;
  return productosFiltrados.value.slice(start, start + itemsPerPage);
});

// ¿El formulario tiene un precio web válido (mayor que 0)? Es obligatorio para salir en la tienda.
const tienePrecioWebForm = computed(() => {
  const w = form.value.precio_web;
  return w !== '' && w !== null && !isNaN(Number(w)) && Number(w) > 0;
});

const formularioInvalido = computed(() => {
  const precio = Number(form.value.precio);
  const webVacio = form.value.precio_web === '' || form.value.precio_web === null;
  const web = Number(form.value.precio_web);
  return !form.value.nombre.trim()
    || form.value.precio === '' || isNaN(precio) || precio < 0
    || (!webVacio && (isNaN(web) || web < 0))                // el precio web es opcional...
    || (Number(form.value.en_tienda) === 1 && !tienePrecioWebForm.value);   // ...salvo para salir en la tienda
});

// Vista previa: la imagen recién elegida, o la que ya tiene el producto
const previsualizacion = computed(() => {
  if (urlTemporal.value) return urlTemporal.value;
  return form.value.imagen ? `/uploads/productos/${form.value.imagen}` : null;
});

const liberarUrlTemporal = () => {
  if (urlTemporal.value) URL.revokeObjectURL(urlTemporal.value);
  urlTemporal.value = null;
};

const elegirImagen = (e) => {
  const file = e.target.files[0];
  liberarUrlTemporal();
  imagenNueva.value = file || null;
  if (file) urlTemporal.value = URL.createObjectURL(file);
};

// Las opciones incluyen servicios ya guardados aunque hoy no estén en el catálogo
const opcionesServicios = computed(() => {
  const mapa = new Map();
  [...nombresServicios.value, ...form.value.servicios_relacionados].forEach(n => {
    if (!mapa.has(n.toLowerCase())) mapa.set(n.toLowerCase(), n);
  });
  return [...mapa.values()].sort((a, b) => a.localeCompare(b, 'es'));
});

const toggleServicio = (nombre) => {
  const lista = form.value.servicios_relacionados;
  const i = lista.findIndex(s => s.toLowerCase() === nombre.toLowerCase());
  if (i > -1) lista.splice(i, 1);
  else lista.push(nombre);
};

const abrirFormulario = (p = null) => {
  liberarUrlTemporal();
  imagenNueva.value = null;
  form.value = p
    ? { ...p, descripcion: p.descripcion ?? '', precio_web: p.precio_web ?? '', en_tienda: Number(p.en_tienda) || 0, stock: p.stock ?? '', servicios_relacionados: [...(p.servicios_relacionados || [])] }
    : formVacio();
  mostrarForm.value = true;
};

const guardarProducto = async () => {
  if (formularioInvalido.value || guardando.value) return;
  guardando.value = true;

  const fd = new FormData();
  if (form.value.id) fd.append('id', form.value.id);
  fd.append('nombre', form.value.nombre.trim());
  fd.append('descripcion', form.value.descripcion || '');
  fd.append('precio', form.value.precio);
  fd.append('precio_web', form.value.precio_web === null ? '' : form.value.precio_web);
  fd.append('stock', form.value.stock === null ? '' : form.value.stock);
  fd.append('activo', form.value.activo);
  fd.append('en_tienda', Number(form.value.en_tienda) === 1 ? 1 : 0);
  fd.append('servicios_relacionados', JSON.stringify(form.value.servicios_relacionados));
  if (imagenNueva.value) fd.append('imagen', imagenNueva.value);

  try {
    const res = await fetch('/backend/api/gestion_productos.php', { method: 'POST', credentials: 'include', body: fd });
    const data = await res.json();
    if (!res.ok || data.success === false) throw new Error(data.error || 'No se pudo guardar el producto');
    mostrarForm.value = false;
    liberarUrlTemporal();
    await cargarProductos();
  } catch (e) {
    console.error(e);
    alert(e.message);
  } finally {
    guardando.value = false;
  }
};

const toggleEstado = async (p) => {
  const anterior = p.activo;
  const nuevo = Number(p.activo) === 1 ? 0 : 1;
  p.activo = nuevo;

  const fd = new FormData();
  fd.append('id', p.id);
  fd.append('activo', nuevo);

  try {
    const res = await fetch('/backend/api/gestion_productos.php', { method: 'POST', credentials: 'include', body: fd });
    const data = await res.json();
    if (!res.ok || data.success === false) throw new Error(data.error || 'Error al cambiar el estado');
  } catch (e) {
    p.activo = anterior; // el backend no lo guardó: deshacemos el cambio visual
    console.error(e);
    alert('No se ha podido cambiar el estado del producto.');
  }
};

onMounted(() => {
  cargarProductos();
  cargarNombresServicios();
});
onBeforeUnmount(liberarUrlTemporal);
</script>

<style scoped>
/* Cabecera */
.section-header { display: flex; justify-content: space-between; align-items: flex-end; margin-bottom: 30px; padding-bottom: 10px; border-bottom: 1px solid #f0f0f0; }
.header-left .breadcrumb { display: flex; align-items: center; gap: 8px; font-size: 0.8rem; color: #999; margin-bottom: 8px; text-transform: uppercase; }
.breadcrumb .current { color: #e75480; font-weight: 600; }
.title-container { display: flex; align-items: center; gap: 15px; }
.title-container h1 { margin: 0; font-size: 1.8rem; color: #2c3e50; font-weight: 800; }
.badge-count { background: #fdf2f5; color: #e75480; padding: 4px 12px; border-radius: 20px; font-size: 0.75rem; font-weight: 600; border: 1px solid #f9dbe5; }
.btn-nuevo { background: linear-gradient(135deg, #e75480 0%, #c13660 100%); color: white; border: none; padding: 12px 24px; border-radius: 10px; font-weight: 600; display: flex; align-items: center; gap: 10px; box-shadow: 0 4px 15px rgba(231, 84, 128, 0.3); cursor: pointer; }
.header-actions { display: flex; gap: 15px; align-items: center; }
.filters { display: flex; gap: 10px; }
.search-box { position: relative; }
.search-box input { padding: 10px 10px 10px 35px; border: 1px solid #ddd; border-radius: 8px; width: 250px; }
.search-box i { position: absolute; left: 12px; top: 12px; color: #999; }
.status-select { padding: 10px; border-radius: 8px; border: 1px solid #ddd; background: white; }

/* Formulario */
.form-card { background: white; padding: 30px; border-radius: 16px; margin-bottom: 30px; box-shadow: 0 10px 30px rgba(0, 0, 0, 0.08); border: 1px solid #f0f0f0; }
.form-card h3 { margin-top: 0; margin-bottom: 25px; color: #2c3e50; border-left: 4px solid #e75480; padding-left: 15px; font-size: 1.2rem; }
.form-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 20px; }
.input-group { display: flex; flex-direction: column; gap: 8px; }
.full-width { grid-column: 1 / -1; }
.input-group label { font-size: 0.85rem; font-weight: 700; color: #4a5568; text-transform: uppercase; letter-spacing: 0.5px; }
.input-group input[type="text"],
.input-group input[type="number"],
.input-group textarea { padding: 12px; border: 2px solid #f1f5f9; border-radius: 10px; background: #f8fafc; transition: 0.3s; font-size: 0.95rem; font-family: inherit; }
.input-group input:focus,
.input-group textarea:focus { border-color: #e75480; background: white; outline: none; box-shadow: 0 0 0 4px rgba(231, 84, 128, 0.1); }
.ayuda { color: #94a3b8; font-size: 0.78rem; }

.file-input-wrapper input[type="file"] { display: none; }
.file-input-wrapper .file-custom { display: inline-flex; align-items: center; gap: 8px; padding: 12px; border: 2px dashed #e2e8f0; border-radius: 10px; background: #f8fafc; color: #64748b; cursor: pointer; text-transform: none; letter-spacing: 0; font-weight: 600; transition: 0.2s; }
.file-input-wrapper .file-custom:hover { border-color: #e75480; color: #e75480; }
.preview-img { max-width: 160px; max-height: 160px; object-fit: cover; border-radius: 12px; border: 1px solid #eee; }

.form-actions { grid-column: 1 / -1; display: flex; justify-content: flex-end; gap: 12px; margin-top: 10px; padding-top: 20px; border-top: 1px solid #f1f5f9; }
.btn-save { background: linear-gradient(135deg, #2ecc71 0%, #27ae60 100%); color: white; border: none; padding: 14px 30px; border-radius: 12px; font-weight: 700; cursor: pointer; display: flex; align-items: center; gap: 8px; }
.btn-save:disabled { opacity: 0.5; cursor: not-allowed; }
.btn-cancel { background: #f1f5f9; color: #64748b; border: none; padding: 14px 30px; border-radius: 12px; font-weight: 700; cursor: pointer; }

/* Tabla */
.table-card { background: white; border-radius: 12px; box-shadow: 0 4px 20px rgba(0,0,0,0.05); overflow: hidden; }
.custom-table { width: 100%; border-collapse: collapse; }
.custom-table th { background: #f8f9fa; padding: 15px; text-align: left; color: #888; font-size: 0.75rem; text-transform: uppercase; }
.custom-table td { padding: 15px; border-bottom: 1px solid #eee; vertical-align: middle; color: #334155; }
.producto-precio { font-weight: 800; color: #2c3e50; white-space: nowrap; }
.precios-cell { display: flex; flex-direction: column; gap: 4px; }
.precio-linea { display: flex; align-items: baseline; gap: 8px; }
.precio-linea small { width: 52px; font-size: 0.68rem; font-weight: 700; text-transform: uppercase; letter-spacing: 0.4px; color: #94a3b8; }
.precio-web { color: #64748b; font-size: 0.85rem; white-space: nowrap; }
.check-tienda { display: flex; align-items: flex-start; gap: 12px; padding: 14px 16px; border: 2px solid #f1f5f9; border-radius: 12px; background: #f8fafc; cursor: pointer; text-transform: none; letter-spacing: 0; font-weight: 400; }
.check-tienda input { width: 18px; height: 18px; margin-top: 2px; flex-shrink: 0; accent-color: #e75480; cursor: pointer; }
.check-tienda span { display: flex; flex-direction: column; gap: 2px; }
.check-tienda strong { color: #2c3e50; font-size: 0.95rem; }
.check-tienda small { color: #94a3b8; font-size: 0.8rem; }
.check-tienda.check-desactivado { opacity: 0.85; }
.aviso-tienda { color: #d97706; font-size: 0.8rem; margin-top: 6px; display: block; }
.tag-tienda { display: inline-flex; align-items: center; gap: 5px; align-self: flex-start; margin-top: 3px; background: #ecfdf5; color: #059669; border-radius: 6px; padding: 1px 8px; font-size: 0.7rem; font-weight: 700; }
.aviso-ahorro { display: flex; align-items: center; gap: 8px; background: #f0fdf4; color: #15803d; border: 1px solid #bbf7d0; border-radius: 10px; padding: 10px 14px; font-size: 0.88rem; }
.text-right { text-align: right; }
.id-cell { font-family: 'Consolas', monospace; color: #94a3b8; font-size: 0.85rem; font-weight: 600; }
.producto-desactivado { opacity: 0.5; background: #f9f9f9; }

.producto-cell { display: flex; align-items: center; gap: 12px; }
.producto-thumb { width: 48px; height: 48px; border-radius: 10px; object-fit: cover; flex-shrink: 0; border: 1px solid #f0f0f0; }
.producto-thumb.placeholder { display: flex; align-items: center; justify-content: center; background: #fdf2f5; color: #e75480; }
.text-wrapper { display: flex; flex-direction: column; }
.producto-nombre { font-weight: 700; color: #2c3e50; }
.producto-desc { font-size: 0.75rem; color: #94a3b8; }

/* Servicios relacionados */
.chips-servicios { display: flex; flex-wrap: wrap; gap: 8px; }
.chip-servicio { background: white; border: 1px solid #e2e8f0; border-radius: 20px; padding: 6px 14px; font-size: 0.85rem; color: #64748b; cursor: pointer; transition: 0.15s; }
.chip-servicio:hover { border-color: #e75480; color: #e75480; }
.chip-servicio.activo { background: #fce7ef; border-color: #e75480; color: #c13660; font-weight: 600; }
.tags-relacion { display: flex; flex-wrap: wrap; gap: 4px; margin-top: 4px; }
.tag-relacion { background: #f0f4ff; color: #4f46e5; border-radius: 6px; padding: 1px 8px; font-size: 0.7rem; font-weight: 600; }
.ofertas-texto { font-size: 0.8rem; color: #64748b; white-space: nowrap; }
.ofertas-texto strong { color: #2c3e50; }

.stock-tag { display: inline-block; padding: 3px 10px; border-radius: 20px; font-size: 0.75rem; font-weight: 600; background: #f1f5f9; color: #475569; }
.stock-ilimitado { background: #eff6ff; color: #2563eb; }
.stock-bajo { background: #fef3c7; color: #d97706; }
.stock-agotado { background: #fee2e2; color: #dc2626; }

.btn-icon { background: none; border: none; cursor: pointer; padding: 8px; border-radius: 8px; color: #64748b; font-size: 1rem; transition: 0.2s; }
.btn-icon.edit:hover { background: #fdf2f5; color: #e75480; }

.switch { position: relative; display: inline-block; width: 40px; height: 20px; }
.switch input { opacity: 0; width: 0; height: 0; }
.slider { position: absolute; cursor: pointer; inset: 0; background-color: #ccc; transition: .4s; border-radius: 20px; }
.slider:before { position: absolute; content: ""; height: 14px; width: 14px; left: 3px; bottom: 3px; background-color: white; transition: .4s; border-radius: 50%; }
input:checked + .slider { background-color: #28a745; }
input:checked + .slider:before { transform: translateX(20px); }

.estado-vacio { display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 10px; padding: 48px 24px; color: #94a3b8; text-align: center; }
.estado-vacio i { font-size: 2rem; }
.estado-vacio.error { color: #ef4444; }

.pagination { padding: 15px; display: flex; justify-content: center; align-items: center; gap: 15px; border-top: 1px solid #eee; }
.btn-page { padding: 5px 12px; border-radius: 4px; border: 1px solid #ddd; background: white; cursor: pointer; }
.btn-page:disabled { opacity: 0.5; cursor: not-allowed; }

/* Transiciones */
.slide-enter-active, .slide-leave-active { transition: all 0.4s ease; }
.slide-enter-from, .slide-leave-to { opacity: 0; transform: translateY(-30px); }

/* Responsive */
@media (max-width: 1100px) {
  .section-header { flex-direction: column; align-items: stretch; gap: 15px; }
  .header-actions { flex-wrap: wrap; }
  .filters { flex: 1; flex-wrap: wrap; }
  .search-box { flex: 1; min-width: 200px; }
  .search-box input { width: 100%; box-sizing: border-box; }
  .status-select { flex: 1; min-width: 150px; }
  .btn-nuevo { justify-content: center; }
}

@media (max-width: 768px) {
  .title-container h1 { font-size: 1.4rem; }
  .header-actions { flex-direction: column; align-items: stretch; }
  .btn-nuevo { width: 100%; }

  .custom-table thead { display: none; }
  .custom-table, .custom-table tbody, .custom-table tr, .custom-table td { display: block; width: 100%; box-sizing: border-box; }
  .custom-table tr { padding: 12px 16px; border-bottom: 1px solid #eee; }
  .custom-table td { padding: 8px 0; border: none; display: flex; justify-content: space-between; align-items: center; gap: 12px; }
  .custom-table td::before { content: attr(data-label); font-size: 0.7rem; text-transform: uppercase; letter-spacing: 0.5px; font-weight: 700; color: #94a3b8; flex-shrink: 0; }
  .pagination { flex-wrap: wrap; gap: 10px; }
}

@media (max-width: 600px) {
  .form-grid { grid-template-columns: 1fr; }
  .form-card { padding: 20px; }
  .form-actions { flex-direction: column-reverse; }
  .btn-save, .btn-cancel { width: 100%; justify-content: center; }
}
</style>
