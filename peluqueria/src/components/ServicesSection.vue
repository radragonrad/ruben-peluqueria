<!-- src/components/ServicesSection.vue -->
<template>
  <section id="servicios" class="services-section">
    <div class="container">
      <h2 class="section-title">Servicios</h2>
      <p class="section-subtitle">Cortes Profesionales</p>
      
      <!-- Mensaje de carga -->
      <div v-if="loading" class="loading">
        Cargando servicios...
      </div>
      
      <!-- Mensaje de error -->
      <div v-else-if="error" class="error">
        {{ error }}
      </div>
      
      <!-- Lista de servicios (agrupados por nombre: un mismo servicio puede
           ofrecerlo más de un peluquero, cada uno con su propio precio) -->
      <div v-else class="services-grid">

        <div
          v-for="grupo in serviciosAgrupados"
          :key="grupo.nombre"
          class="service-card"
        >
          <div class="icon">
            <img :src="`/img-icons/${grupo.icono}`" :alt="grupo.nombre" class="service-svg-icon">
          </div>
          <h3>{{ grupo.nombre }}</h3>
          <p>{{ grupo.descripcion || 'Descripción no disponible' }}</p>

          <div v-if="store.state.usuarioLogueado" style="margin-top:1rem;">
            <div class="service-price" style="font-weight:bold; color:#e75480; margin-bottom:0.5rem;">
              {{ grupo.precioMin === grupo.precioMax ? '' : 'Desde ' }}{{ grupo.precioMin.toFixed(2) }}€
            </div>

            <button @click="abrirReserva(grupo.items)" class="btn-reserva" style="background:#e75480; color:white; border:none; padding:0.5rem 1rem; border-radius:5px; cursor:pointer; width:100%; font-weight:bold;">Reservar Cita</button>
          </div>
          <div v-else style="margin-top:1rem;">
            <router-link to="/login" style="color:#e75480; font-size:0.9rem; text-decoration:none;">
              Inicia sesión para reservar
            </router-link>
          </div>
        </div>
      </div>
    </div>
  </section>
</template>

<script>
import { ref, computed, onMounted } from 'vue';
import { useStore } from '../store.js';

export default {
  setup() {
    const store = useStore();
    const loading = ref(true);
    const error = ref(null);

    // Un mismo servicio (mismo nombre) puede ofrecerlo varios peluqueros,
    // cada uno con su propia fila en `servicios` (id, precio, duración...).
    // Los agrupamos por nombre para mostrar UNA tarjeta por servicio; el
    // peluquero concreto se elige después, en el paso 1 del modal.
    const serviciosAgrupados = computed(() => {
      const grupos = new Map();
      for (const s of store.state.servicios) {
        if (!grupos.has(s.nombre)) {
          grupos.set(s.nombre, {
            nombre: s.nombre,
            icono: s.icono,
            descripcion: s.descripcion,
            precioMin: parseFloat(s.precio),
            precioMax: parseFloat(s.precio),
            items: []
          });
        }
        const grupo = grupos.get(s.nombre);
        const precio = parseFloat(s.precio);
        grupo.precioMin = Math.min(grupo.precioMin, precio);
        grupo.precioMax = Math.max(grupo.precioMax, precio);
        grupo.items.push(s);
      }
      return Array.from(grupos.values());
    });

    onMounted(async () => {
      try {

        const response = await fetch('/backend/api/get_servicios.php');
        const data = await response.json();


        store.setServicios(data); // ✅ Ahora es reactivo

        loading.value = false;


      } catch (err) {
        console.error('Error:', err);
        error.value = 'Error al cargar servicios';
        loading.value = false;
      }
    });

    const abrirReserva = (grupoItems) => {
      store.abrirModal(grupoItems);
    };

    return {
      store,
      loading,
      error,
      serviciosAgrupados,
      abrirReserva
    };
  }
};
</script>

<style scoped>
.loading, .error {
  text-align: center;
  padding: 2rem;
  color: #f0f0f0;
}

.error {
  color: #ff6b6b;
}
</style>