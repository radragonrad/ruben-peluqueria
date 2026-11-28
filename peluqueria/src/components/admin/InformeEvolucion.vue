<template>
  <div class="informe-card">

    <!-- ── Filtros ── -->
    <div class="filtros">

      <div class="fila">
        <div class="grupo">
          <span class="grupo-label">Qué medir</span>
          <div class="seg">
            <button :class="{ activo: metrica === 'ganancia' }" @click="metrica = 'ganancia'">Ganancia</button>
            <button :class="{ activo: metrica === 'ventas' }" @click="metrica = 'ventas'">Ventas</button>
            <button :class="{ activo: metrica === 'usuarios' }" @click="metrica = 'usuarios'">Usuarios registrados</button>
          </div>
        </div>

        <div class="grupo">
          <span class="grupo-label">Modo</span>
          <div class="seg">
            <button :class="{ activo: modo === 'periodo' }" @click="modo = 'periodo'">Periodo</button>
            <button :class="{ activo: modo === 'meses' }" @click="modo = 'meses'">Comparar meses</button>
          </div>
        </div>

        <label class="check">
          <input type="checkbox" v-model="acumulado">
          Acumulado
        </label>

        <label class="check" title="Los usuarios eliminados dejan de contar a partir de su fecha de eliminación; lo anterior sigue contando">
          <input type="checkbox" v-model="excluirEliminados">
          Excluir usuarios eliminados
        </label>
      </div>

      <!-- Modo periodo -->
      <div v-if="modo === 'periodo'" class="fila">
        <div class="grupo">
          <span class="grupo-label">Periodo</span>
          <div class="presets">
            <button
              v-for="p in PRESETS"
              :key="p.id"
              :class="{ activo: presetActivo === p.id }"
              @click="preset(p)"
            >{{ p.label }}</button>
          </div>
        </div>
        <div class="grupo">
          <span class="grupo-label">Desde</span>
          <input type="date" v-model="desde" :max="hasta">
        </div>
        <div class="grupo">
          <span class="grupo-label">Hasta</span>
          <input type="date" v-model="hasta" :min="desde">
        </div>
        <div class="grupo">
          <span class="grupo-label">Agrupar por</span>
          <div class="seg">
            <button :class="{ activo: agrupar === 'dia' }" @click="agrupar = 'dia'">Día</button>
            <button :class="{ activo: agrupar === 'mes' }" @click="agrupar = 'mes'">Mes</button>
          </div>
        </div>
      </div>

      <!-- Modo comparar meses -->
      <div v-else class="fila">
        <div class="grupo">
          <span class="grupo-label">Meses a comparar</span>
          <div class="chips">
            <button
              v-for="m in mesesDisponibles"
              :key="m"
              class="chip-sel"
              :class="{ activo: mesesSel.includes(m) }"
              @click="toggleMes(m)"
            >{{ nombreMes(m, false) }}</button>
          </div>
        </div>
      </div>

      <div v-if="metrica === 'ganancia'" class="fila">
        <div class="grupo">
          <span class="grupo-label">Mostrar</span>
          <div class="chips">
            <button
              v-for="c in COMPONENTES"
              :key="c.id"
              class="chip-sel"
              :class="{ activo: componentes.includes(c.id) }"
              @click="toggleComponente(c.id)"
            >{{ c.label }}</button>
            <button class="chip-sel chip-todos" @click="verTodos">Todos</button>
          </div>
        </div>
      </div>

      <div class="fila">
        <div class="grupo">
          <span class="grupo-label">Peluqueros</span>
          <div class="chips">
            <button
              v-for="k in claves"
              :key="k"
              class="chip-sel"
              :class="{ activo: clavesActivas.includes(k), deshabilitado: metrica === 'usuarios' }"
              :disabled="metrica === 'usuarios'"
              @click="toggleClave(k)"
            >{{ nombreClave(k) }}</button>
          </div>
        </div>
      </div>

      <p v-if="metrica === 'usuarios'" class="nota">
        <i class="fas fa-info-circle"></i>
        Los clientes registrados no se asignan a un peluquero, por eso solo se muestra el total.
      </p>
      <p v-else-if="metrica === 'ganancia' && clavesActivas.some(k => k !== 'total')" class="nota">
        <i class="fas fa-info-circle"></i>
        La ganancia de un peluquero cuenta los servicios y productos de las citas que completó. Las ventas extra y los gastos de caja
        no se asignan a ningún peluquero y solo entran en «Total negocio», igual que la tienda online: no hay series de tienda, ventas extra ni gastos por peluquero.
      </p>
      <p v-if="construccion.truncado" class="nota nota-aviso">
        <i class="fas fa-exclamation-triangle"></i>
        Se muestran las primeras {{ MAX_SERIES }} series. Reduce los meses o los peluqueros seleccionados.
      </p>
    </div>

    <!-- ── Gráfico ── -->
    <div class="grafico-wrap">
      <canvas ref="canvas" role="img" :aria-label="`Evolución de ${tituloMetrica.toLowerCase()}`"></canvas>

      <div v-if="cargando" class="overlay"><i class="fas fa-spinner fa-spin"></i> Cargando...</div>
      <div v-else-if="error" class="overlay overlay-error"><i class="fas fa-exclamation-circle"></i> {{ error }}</div>
      <div v-else-if="!rangoValido" class="overlay"><i class="fas fa-calendar-alt"></i> Elige un periodo válido.</div>
      <div v-else-if="sinDatos" class="overlay"><i class="fas fa-chart-line"></i> No hay datos en este periodo.</div>
    </div>

    <!-- ── Tabla resumen (también sirve como vista accesible del gráfico) ── -->
    <div v-if="!cargando && !error && !sinDatos && resumen.length" class="tabla-wrapper">
      <table>
        <thead>
          <tr>
            <th>Serie</th>
            <th class="num">Total</th>
            <th class="num">{{ etiquetaMedia }}</th>
            <th class="num">Mejor {{ modo === 'meses' ? 'día' : (agrupar === 'mes' ? 'mes' : 'día') }}</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="s in resumen" :key="s.label">
            <td><span class="swatch" :style="{ background: s.color }"></span>{{ s.label }}</td>
            <td class="num"><strong>{{ fmt(s.total) }}</strong></td>
            <td class="num">{{ fmt(s.media, 1) }}</td>
            <td class="num">
              <template v-if="s.mejorEtiqueta">
                {{ fmt(s.mejor) }} <span class="muted">· {{ s.mejorEtiqueta }}</span>
              </template>
              <span v-else class="muted">—</span>
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <p class="definiciones">
      <strong>Ganancia</strong> = servicios completados + productos vendidos con la cita + pedidos de la tienda online entregados + ventas extra − gastos de caja (lo anotado como deuda no cuenta).
      <strong>Ventas</strong> = citas completadas.
      <strong>Usuarios registrados</strong> = clientes dados de alta, menos los eliminados el día de su eliminación (con «Excluir usuarios eliminados»).
      Con ese check, las citas de un usuario eliminado dejan de contar desde su fecha de eliminación.
      El gráfico muestra el valor de cada día (o de cada mes si agrupas por mes); la columna «Total» de la tabla es la suma del periodo.
      Cada cita cuenta en el día de su fecha, aunque se haya cobrado antes; para ver una cita de mañana, el periodo debe llegar hasta mañana.
    </p>
  </div>
</template>

<script setup>
import { ref, computed, watch, onMounted, onBeforeUnmount } from 'vue';
import {
  Chart, LineController, LineElement, PointElement,
  LinearScale, CategoryScale, Tooltip, Legend,
} from 'chart.js';

Chart.register(LineController, LineElement, PointElement, LinearScale, CategoryScale, Tooltip, Legend);

// Paleta categórica (orden fijo): azul, naranja, aqua, amarillo, magenta, verde, violeta, rojo
const COLORES = ['#2a78d6', '#eb6834', '#1baf7a', '#eda100', '#e87ba4', '#008300', '#4a3aa7', '#e34948'];
const MAX_SERIES = COLORES.length;

// ─── Helpers de fecha (siempre en hora local, sin pasar por UTC) ─────────────
const pad = (n) => String(n).padStart(2, '0');
const fmtISO = (d) => `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
const parseISO = (s) => { const [y, m, d] = s.split('-').map(Number); return new Date(y, m - 1, d); };
const addDias = (d, n) => new Date(d.getFullYear(), d.getMonth(), d.getDate() + n);
const mesKey = (d) => `${d.getFullYear()}-${pad(d.getMonth() + 1)}`;
const diasDelMes = (key) => { const [y, m] = key.split('-').map(Number); return new Date(y, m, 0).getDate(); };
const nombreMes = (key, largo = true) => {
  const [y, m] = key.split('-').map(Number);
  const s = new Date(y, m - 1, 1).toLocaleDateString('es-ES', { month: largo ? 'long' : 'short', year: largo ? 'numeric' : '2-digit' });
  return s.charAt(0).toUpperCase() + s.slice(1);
};

const hoy = new Date();
const hoyISO = fmtISO(hoy);

// ─── Estado de filtros ───────────────────────────────────────────────────────
const metrica = ref('ganancia');          // ganancia | ventas | usuarios
const modo = ref('periodo');              // periodo | meses
const acumulado = ref(false);
const excluirEliminados = ref(true);      // por defecto no cuentan desde su fecha de eliminación
const desde = ref(fmtISO(addDias(hoy, -89)));
const hasta = ref(hoyISO);
const agrupar = ref('dia');               // dia | mes
const seleccion = ref(['total']);         // 'total' o ids de peluquero (string)

// Desglose de la ganancia, igual que en la caja: total = servicios + ventas extra − gastos
const COMPONENTES = [
  { id: 'total', label: 'Total (ganancia)' },
  { id: 'servicios', label: 'Servicios' },
  { id: 'productos', label: 'Productos' },
  { id: 'tienda', label: 'Tienda online' },
  { id: 'extras', label: 'Ventas extra' },
  { id: 'gastos', label: 'Gastos' },
];
const componentes = ref(['total']);
const toggleComponente = (id) => {
  const i = componentes.value.indexOf(id);
  if (i > -1) { if (componentes.value.length > 1) componentes.value.splice(i, 1); }
  else componentes.value.push(id);
};
const verTodos = () => { componentes.value = COMPONENTES.map(c => c.id); };
const mesesSel = ref([mesKey(hoy), mesKey(new Date(hoy.getFullYear(), hoy.getMonth() - 1, 1))]);

// Últimos 12 meses, del más antiguo al actual
const mesesDisponibles = Array.from({ length: 12 }, (_, i) =>
  mesKey(new Date(hoy.getFullYear(), hoy.getMonth() - 11 + i, 1))
);

const PRESETS = [
  { id: '30', label: '30 días', agrupar: 'dia', rango: (h) => ({ desde: fmtISO(addDias(h, -29)), hasta: fmtISO(h) }) },
  { id: '90', label: '90 días', agrupar: 'dia', rango: (h) => ({ desde: fmtISO(addDias(h, -89)), hasta: fmtISO(h) }) },
  { id: '120', label: '120 días', agrupar: 'dia', rango: (h) => ({ desde: fmtISO(addDias(h, -119)), hasta: fmtISO(h) }) },
  { id: 'anio', label: 'Este año', agrupar: 'mes', rango: (h) => ({ desde: `${h.getFullYear()}-01-01`, hasta: fmtISO(h) }) },
  { id: 'anio_ant', label: 'Año anterior', agrupar: 'mes', rango: (h) => ({ desde: `${h.getFullYear() - 1}-01-01`, hasta: `${h.getFullYear() - 1}-12-31` }) },
];

const preset = (p) => {
  const def = PRESETS.find(x => x.id === p.id);
  const r = def.rango(new Date());
  desde.value = r.desde;
  hasta.value = r.hasta;
  agrupar.value = def.agrupar;
};

// El atajo marcado sale de comparar las fechas actuales: si se editan a mano, se desmarca solo
const presetActivo = computed(() =>
  PRESETS.find(p => {
    const r = p.rango(new Date());
    return r.desde === desde.value && r.hasta === hasta.value;
  })?.id ?? null
);

const toggleMes = (m) => {
  const i = mesesSel.value.indexOf(m);
  if (i > -1) { if (mesesSel.value.length > 1) mesesSel.value.splice(i, 1); }
  else mesesSel.value.push(m);
};

// ─── Datos ───────────────────────────────────────────────────────────────────
const datos = ref({ peluqueros: [], servicios: [], caja: [], usuarios: [] });
const cargando = ref(false);
const error = ref(null);

const rango = computed(() => {
  if (modo.value === 'periodo') {
    // Agrupando por mes se ajusta a meses completos, para no mostrar un primer mes a medias
    if (agrupar.value === 'mes' && desde.value && hasta.value) {
      const mesFin = hasta.value.slice(0, 7);
      return { desde: `${desde.value.slice(0, 7)}-01`, hasta: `${mesFin}-${pad(diasDelMes(mesFin))}` };
    }
    return { desde: desde.value, hasta: hasta.value };
  }
  const ms = [...mesesSel.value].sort();
  const ult = ms[ms.length - 1];
  return { desde: `${ms[0]}-01`, hasta: `${ult}-${pad(diasDelMes(ult))}` };
});

const rangoValido = computed(() => {
  const r = rango.value;
  return !!(r.desde && r.hasta && r.desde <= r.hasta);
});

let reqId = 0;
const cargar = async () => {
  if (!rangoValido.value) return;
  const id = ++reqId;
  cargando.value = true;
  error.value = null;
  try {
    const { desde: d, hasta: h } = rango.value;
    const excluir = excluirEliminados.value ? 1 : 0;
    const res = await fetch(`/backend/api/get_evolucion.php?desde=${d}&hasta=${h}&excluir_eliminados=${excluir}`, { credentials: 'include' });
    const data = await res.json();
    if (id !== reqId) return;
    if (!data.success) throw new Error(data.error || 'Error desconocido');
    datos.value = data;
  } catch (e) {
    if (id === reqId) error.value = e.message;
  } finally {
    if (id === reqId) cargando.value = false;
  }
};

watch(() => `${rango.value.desde}|${rango.value.hasta}|${excluirEliminados.value}`, cargar, { immediate: true });

// Índices por fecha para consultar rápido
const indice = computed(() => {
  const serv = {}, prod = {}, tienda = {}, caja = {}, usr = {}, baj = {};
  for (const r of datos.value.servicios) {
    (serv[r.fecha] ??= {})[String(r.peluquero_id)] = { ventas: Number(r.ventas), ingresos: Number(r.ingresos) };
  }
  for (const r of datos.value.productos || []) {
    (prod[r.fecha] ??= {})[String(r.peluquero_id)] = Number(r.ingresos);
  }
  for (const r of datos.value.tienda || []) tienda[r.fecha] = Number(r.ingresos);
  for (const r of datos.value.caja) {
    caja[r.fecha] = { extra: Number(r.ingresos_extra), gastos: Number(r.gastos) };
  }
  for (const r of datos.value.usuarios) usr[r.fecha] = Number(r.nuevos);
  for (const r of datos.value.bajas || []) baj[r.fecha] = Number(r.bajas);
  return { serv, prod, tienda, caja, usr, baj };
});

// ─── Peluqueros (claves de serie) ────────────────────────────────────────────
const claves = computed(() => ['total', ...datos.value.peluqueros.map(p => String(p.id))]);
const nombreClave = (k) =>
  k === 'total' ? 'Total negocio'
    : (datos.value.peluqueros.find(p => String(p.id) === k)?.nombre || 'Sin asignar');

// Siempre en el orden canónico: así cada peluquero conserva su color al filtrar
const clavesActivas = computed(() => {
  if (metrica.value === 'usuarios') return ['total'];
  return claves.value.filter(k => seleccion.value.includes(k));
});

const toggleClave = (k) => {
  const i = seleccion.value.indexOf(k);
  if (i > -1) { if (seleccion.value.length > 1) seleccion.value.splice(i, 1); }
  else seleccion.value.push(k);
};

// ─── Cálculo de series ───────────────────────────────────────────────────────
const valorDia = (fecha, key, comp = 'total') => {
  // Altas del día menos las bajas (el backend solo envía bajas con el check activado)
  if (metrica.value === 'usuarios') return (indice.value.usr[fecha] || 0) - (indice.value.baj[fecha] || 0);

  const dia = indice.value.serv[fecha] || {};
  const filas = key === 'total' ? Object.values(dia) : (dia[key] ? [dia[key]] : []);

  if (metrica.value === 'ventas') return filas.reduce((s, f) => s + f.ventas, 0);

  const ingServicios = filas.reduce((s, f) => s + f.ingresos, 0);

  // Los productos van con la cita, así que sí se asignan al peluquero de la cita
  const prodDia = indice.value.prod[fecha] || {};
  const ingProductos = key === 'total'
    ? Object.values(prodDia).reduce((s, v) => s + v, 0)
    : (prodDia[key] || 0);

  if (comp === 'servicios') return ingServicios;
  if (comp === 'productos') return ingProductos;

  // Un peluquero no tiene tienda, ventas extra ni gastos asignados: su total son servicios + productos
  if (key !== 'total') return ingServicios + ingProductos;

  const ingTienda = indice.value.tienda[fecha] || 0;   // pedidos online recogidos y cobrados ese día
  const c = indice.value.caja[fecha];
  const extras = c ? c.extra : 0;
  const gastos = c ? c.gastos : 0;
  if (comp === 'tienda') return ingTienda;
  if (comp === 'extras') return extras;
  if (comp === 'gastos') return gastos;
  return ingServicios + ingProductos + ingTienda + extras - gastos;
};

// Componentes que se dibujan: solo la ganancia se desglosa en total / ventas / gastos
const componentesActivos = computed(() =>
  metrica.value === 'ganancia'
    ? COMPONENTES.map(c => c.id).filter(id => componentes.value.includes(id))
    : [null]
);
const nombreComponente = (id) => COMPONENTES.find(c => c.id === id)?.label ?? '';
// Las ventas extra y los gastos de caja no se asignan a un peluquero: no hay esas series por peluquero
const aplica = (key, comp) => key === 'total' || ['total', 'servicios', 'productos'].includes(comp);

const etiquetaSerie = ({ mes, key, comp, keys, comps }) => {
  const partes = [];
  if (mes) partes.push(mes);
  if (keys.length > 1) partes.push(nombreClave(key));
  if (comps.length > 1) partes.push(nombreComponente(comp));
  if (!partes.length) partes.push(nombreClave(key));
  return partes.join(' · ');
};

const construccion = computed(() => {
  const keys = clavesActivas.value;
  const comps = componentesActivos.value;
  let labels = [];
  let series = [];

  if (modo.value === 'periodo') {
    if (!rangoValido.value) return { labels, series, truncado: false };

    const ini = parseISO(rango.value.desde);
    const fin = parseISO(rango.value.hasta);
    const dias = [];
    for (let d = ini; d <= fin; d = addDias(d, 1)) dias.push(fmtISO(d));

    const porMes = agrupar.value === 'mes';
    const conAnio = dias.length > 366;
    const bucketDe = (f) => (porMes ? f.slice(0, 7) : f);
    const buckets = [...new Set(dias.map(bucketDe))];
    labels = buckets.map(b => porMes
      ? nombreMes(b, false)
      : `${b.slice(8, 10)}/${b.slice(5, 7)}${conAnio ? '/' + b.slice(2, 4) : ''}`);
    const posicion = Object.fromEntries(buckets.map((b, i) => [b, i]));
    const inicioBucket = buckets.map(b => (porMes ? `${b}-01` : b));

    for (const k of keys) {
      for (const comp of comps) {
        if (!aplica(k, comp)) continue;
        const raw = buckets.map(() => 0);
        for (const f of dias) {
          raw[posicion[bucketDe(f)]] += valorDia(f, k, comp);
        }
        // Un periodo que empieza en el futuro y no tiene nada cobrado se deja vacío (para que la línea
        // no caiga a 0). Si ya hay citas completadas con fecha futura, sí se cuentan en su día.
        buckets.forEach((_, i) => {
          if (inicioBucket[i] > hoyISO && raw[i] === 0) raw[i] = null;
        });
        series.push({ label: etiquetaSerie({ key: k, comp, keys, comps }), raw });
      }
    }
  } else {
    const meses = [...mesesSel.value].sort();
    const maxDias = Math.max(...meses.map(diasDelMes));
    labels = Array.from({ length: maxDias }, (_, i) => String(i + 1));

    for (const m of meses) {
      const dim = diasDelMes(m);
      const soloMes = keys.length === 1 && comps.length === 1;
      for (const k of keys) {
        for (const comp of comps) {
          if (!aplica(k, comp)) continue;
          const raw = labels.map((_, i) => {
            const dia = i + 1;
            if (dia > dim) return null;
            const f = `${m}-${pad(dia)}`;
            const v = valorDia(f, k, comp);
            // Día futuro sin nada cobrado: vacío; con citas ya completadas: se muestra su valor
            return f > hoyISO && v === 0 ? null : v;
          });
          series.push({
            label: etiquetaSerie({ mes: nombreMes(m, soloMes), key: k, comp, keys, comps }),
            raw,
          });
        }
      }
    }
  }

  const truncado = series.length > MAX_SERIES;
  series = series.slice(0, MAX_SERIES).map((s, i) => ({ ...s, color: COLORES[i] }));
  return { labels, series, truncado };
});

const acumular = (raw) => {
  let acc = 0;
  return raw.map(v => (v === null ? null : (acc += v)));
};

const sinDatos = computed(() =>
  !construccion.value.series.some(s => s.raw.some(v => v !== null && v !== 0))
);

// ─── Resumen ─────────────────────────────────────────────────────────────────
const etiquetaMedia = computed(() =>
  modo.value === 'periodo' && agrupar.value === 'mes' ? 'Media mensual' : 'Media diaria'
);

const resumen = computed(() => {
  const { labels, series } = construccion.value;
  return series.map(s => {
    let total = 0, n = 0, mejor = null, mejorIdx = -1;
    s.raw.forEach((v, i) => {
      if (v === null) return;
      total += v; n++;
      if (mejor === null || v > mejor) { mejor = v; mejorIdx = i; }
    });
    const mejorEtiqueta = mejor && mejor > 0
      ? (modo.value === 'meses' ? `día ${labels[mejorIdx]}` : labels[mejorIdx])
      : null;
    return { label: s.label, color: s.color, total, media: n ? total / n : 0, mejor, mejorEtiqueta };
  });
});

// ─── Formato ─────────────────────────────────────────────────────────────────
const tituloMetrica = computed(() =>
  ({ ganancia: 'Ganancia', ventas: 'Ventas', usuarios: 'Usuarios registrados' })[metrica.value]
);
const num = (v, dec = 0) => Number(v).toLocaleString('es-ES', { maximumFractionDigits: dec });
const euro = (v) => Number(v).toLocaleString('es-ES', { style: 'currency', currency: 'EUR' });
const fmt = (v, dec = 0) => (metrica.value === 'ganancia' ? euro(v) : num(v, dec));

// ─── Gráfico ─────────────────────────────────────────────────────────────────
const canvas = ref(null);
let chart = null; // sin ref: Chart.js no debe pasar por el proxy reactivo de Vue

const opciones = () => ({
  responsive: true,
  maintainAspectRatio: false,
  interaction: { mode: 'index', intersect: false },
  plugins: {
    legend: {
      display: construccion.value.series.length > 1,
      position: 'bottom',
      labels: { usePointStyle: true, boxWidth: 8, boxHeight: 8, color: '#52514e', padding: 16 },
    },
    tooltip: {
      callbacks: {
        title: (items) => (modo.value === 'meses' ? `Día ${items[0].label}` : items[0].label),
        label: (c) => ` ${c.dataset.label}: ${c.parsed.y === null ? '—' : fmt(c.parsed.y)}`,
      },
    },
  },
  scales: {
    x: {
      grid: { display: false },
      border: { color: '#c3c2b7' },
      ticks: { color: '#898781', maxTicksLimit: 12, maxRotation: 0 },
    },
    y: {
      beginAtZero: true,
      grid: { color: '#e1e0d9' },
      border: { display: false },
      ticks: {
        color: '#898781',
        precision: 0,
        callback: (v) => (metrica.value === 'ganancia' ? `${num(v)} €` : num(v)),
      },
    },
  },
});

const render = () => {
  if (!canvas.value) return;
  const { labels, series } = construccion.value;
  const datasets = series.map(s => ({
    label: s.label,
    data: acumulado.value ? acumular(s.raw) : s.raw,
    borderColor: s.color,
    backgroundColor: s.color,
    borderWidth: 2,
    pointRadius: 0,
    pointHoverRadius: 5,
    pointHoverBorderWidth: 2,
    pointHoverBorderColor: '#fcfcfb',
    tension: 0.25,
    spanGaps: false,
  }));

  if (chart) {
    chart.data.labels = labels;
    chart.data.datasets = datasets;
    chart.options = opciones();
    chart.update();
  } else {
    chart = new Chart(canvas.value, { type: 'line', data: { labels, datasets }, options: opciones() });
  }
};

onMounted(render);
watch([construccion, acumulado, modo, metrica], render, { flush: 'post' });
onBeforeUnmount(() => { if (chart) { chart.destroy(); chart = null; } });
</script>

<style scoped>
.informe-card {
  background: white;
  border-radius: 14px;
  box-shadow: 0 2px 12px rgba(0,0,0,0.07);
  overflow: hidden;
}

/* --- Filtros --- */
.filtros {
  padding: 20px 24px 8px;
  display: flex;
  flex-direction: column;
  gap: 16px;
  border-bottom: 1px solid #f1f5f9;
}

.fila {
  display: flex;
  flex-wrap: wrap;
  align-items: flex-end;
  gap: 16px 28px;
}

.grupo { display: flex; flex-direction: column; gap: 6px; }

.grupo-label {
  font-size: 0.72rem;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.05em;
  color: #94a3b8;
}

.grupo input[type="date"] {
  border: 1px solid #e2e8f0;
  border-radius: 8px;
  padding: 7px 10px;
  font-size: 0.88rem;
  color: #334155;
  outline: none;
}
.grupo input[type="date"]:focus { border-color: #e75480; }

/* Botones segmentados */
.seg {
  display: inline-flex;
  border: 1px solid #e2e8f0;
  border-radius: 8px;
  overflow: hidden;
}

.seg button {
  background: white;
  border: none;
  padding: 7px 14px;
  font-size: 0.86rem;
  color: #64748b;
  cursor: pointer;
  transition: 0.15s;
}
.seg button + button { border-left: 1px solid #e2e8f0; }
.seg button:hover { background: #fdf2f6; color: #e75480; }
.seg button.activo { background: #e75480; color: white; font-weight: 600; }

.presets { display: flex; gap: 6px; flex-wrap: wrap; }
.presets button {
  background: #f8fafc;
  border: 1px solid #e2e8f0;
  border-radius: 8px;
  padding: 7px 12px;
  font-size: 0.83rem;
  color: #64748b;
  cursor: pointer;
  transition: 0.15s;
}
.presets button:hover { border-color: #e75480; color: #e75480; }
.presets button.activo { background: #fce7ef; border-color: #e75480; color: #c13660; font-weight: 600; }

/* Chips de selección múltiple */
.chips { display: flex; flex-wrap: wrap; gap: 6px; }

.chip-sel {
  background: white;
  border: 1px solid #e2e8f0;
  border-radius: 20px;
  padding: 5px 13px;
  font-size: 0.83rem;
  color: #64748b;
  cursor: pointer;
  transition: 0.15s;
}
.chip-sel:hover:not(:disabled) { border-color: #e75480; color: #e75480; }
.chip-sel.activo { background: #fce7ef; border-color: #e75480; color: #c13660; font-weight: 600; }
.chip-sel.deshabilitado { opacity: 0.5; cursor: not-allowed; }
.chip-todos { border-style: dashed; }

.check {
  display: inline-flex;
  align-items: center;
  gap: 7px;
  font-size: 0.88rem;
  color: #475569;
  cursor: pointer;
  padding-bottom: 7px;
}

.nota {
  margin: 0 0 8px;
  font-size: 0.8rem;
  color: #64748b;
  display: flex;
  gap: 8px;
  align-items: flex-start;
  line-height: 1.45;
}
.nota i { color: #94a3b8; margin-top: 2px; }
.nota-aviso i { color: #d97706; }

/* --- Gráfico --- */
.grafico-wrap {
  position: relative;
  height: 380px;
  padding: 20px 24px 12px;
}

.overlay {
  position: absolute;
  inset: 20px 24px 12px;
  background: rgba(255,255,255,0.92);
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 10px;
  color: #94a3b8;
  font-size: 0.95rem;
}
.overlay-error { color: #ef4444; }

/* --- Tabla resumen --- */
.tabla-wrapper {
  overflow-x: auto;
  border-top: 1px solid #f1f5f9;
}

table {
  width: 100%;
  border-collapse: collapse;
  font-size: 0.88rem;
}

thead th {
  background: #f8f9fa;
  color: #64748b;
  font-weight: 600;
  padding: 11px 14px;
  text-align: left;
  white-space: nowrap;
  text-transform: uppercase;
  font-size: 0.72rem;
  letter-spacing: 0.04em;
}

tbody tr { border-bottom: 1px solid #f1f5f9; }
tbody tr:last-child { border-bottom: none; }
td { padding: 11px 14px; color: #334155; white-space: nowrap; }
.num { text-align: right; }
.muted { color: #94a3b8; font-size: 0.8rem; }

.swatch {
  display: inline-block;
  width: 10px;
  height: 10px;
  border-radius: 50%;
  margin-right: 9px;
}

.definiciones {
  margin: 0;
  padding: 14px 24px 18px;
  font-size: 0.78rem;
  color: #94a3b8;
  line-height: 1.6;
  border-top: 1px solid #f1f5f9;
}

@media (max-width: 700px) {
  .filtros { padding: 16px 14px 6px; }
  .grafico-wrap { height: 320px; padding: 14px 10px 8px; }
  .overlay { inset: 14px 10px 8px; }
  .seg button { padding: 7px 10px; }
}
</style>
