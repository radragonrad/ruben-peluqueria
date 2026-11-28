<template>
  <div class="form-row-icon selector-productos">
    <span class="material-icons icon-label">shopping_bag</span>

    <div class="selector-contenido">
      <span class="selector-titulo">Productos <small>(se cobran en el local)</small></span>

      <div class="selector-lista">
        <div
          v-for="p in catalogo"
          :key="p.id"
          class="selector-item"
          :class="{ elegido: cantidadDe(p.id) > 0 }"
        >
          <div class="selector-info">
            <span class="selector-nombre">{{ p.nombre }}</span>
            <span class="selector-meta">
              {{ Number(p.precio).toFixed(2) }}€
              <template v-if="p.disponible !== null && p.disponible !== undefined">
                · {{ maximoDe(p) }} disp.
              </template>
            </span>
          </div>

          <div class="selector-cantidad">
            <button type="button" class="btn-cant" :disabled="cantidadDe(p.id) === 0" @click="cambiar(p, -1)" aria-label="Quitar uno">−</button>
            <span class="cant-valor">{{ cantidadDe(p.id) }}</span>
            <button type="button" class="btn-cant" :disabled="cantidadDe(p.id) >= maximoDe(p)" @click="cambiar(p, 1)" aria-label="Añadir uno">+</button>
          </div>
        </div>
      </div>

      <div v-if="totalProductos > 0" class="selector-total">
        Productos: <strong>{{ totalProductos.toFixed(2) }}€</strong>
        <template v-if="precioServicio !== null">
          · Total de la cita: <strong>{{ (precioServicio + totalProductos).toFixed(2) }}€</strong>
        </template>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed } from 'vue';

const MAX_POR_PRODUCTO = 5;

const props = defineProps({
  // [{ id, nombre, precio, disponible (null = ilimitado), cantidadActual (unidades que la cita ya lleva) }]
  catalogo: { type: Array, default: () => [] },
  // { [producto_id]: cantidad }
  modelValue: { type: Object, default: () => ({}) },
  // Precio del servicio para mostrar el total de la cita (null = no mostrarlo)
  precioServicio: { type: Number, default: null },
});
const emit = defineEmits(['update:modelValue']);

const cantidadDe = (id) => props.modelValue[id] || 0;

// Las unidades que la cita ya lleva cuentan como disponibles para ella misma
const maximoDe = (p) => {
  if (p.disponible === null || p.disponible === undefined) return MAX_POR_PRODUCTO;
  return Math.min(MAX_POR_PRODUCTO, Number(p.disponible) + (p.cantidadActual || 0));
};

const cambiar = (p, delta) => {
  const nueva = Math.max(0, Math.min(maximoDe(p), cantidadDe(p.id) + delta));
  const copia = { ...props.modelValue };
  if (nueva === 0) delete copia[p.id];
  else copia[p.id] = nueva;
  emit('update:modelValue', copia);
};

const totalProductos = computed(() =>
  props.catalogo.reduce((suma, p) => suma + cantidadDe(p.id) * Number(p.precio), 0)
);
</script>

<style scoped>
.form-row-icon {
  display: flex;
  align-items: flex-start;
  gap: 16px;
  margin-bottom: 16px;
}

.icon-label {
  color: #5f6368;
  margin-top: 6px;
}

.selector-contenido { flex: 1; min-width: 0; }

.selector-titulo {
  display: block;
  font-size: 13px;
  font-weight: 600;
  color: #3c4043;
  margin-bottom: 8px;
}

.selector-titulo small { font-weight: 400; color: #80868b; }

.selector-lista {
  max-height: 190px;
  overflow-y: auto;
  border: 1px solid #dadce0;
  border-radius: 8px;
}

.selector-item {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  padding: 8px 12px;
  border-bottom: 1px solid #f1f3f4;
}

.selector-item:last-child { border-bottom: none; }
.selector-item.elegido { background: #e8f0fe; }

.selector-info { display: flex; flex-direction: column; min-width: 0; }

.selector-nombre {
  font-size: 14px;
  color: #202124;
  font-weight: 500;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.selector-meta { font-size: 12px; color: #80868b; }

.selector-cantidad { display: flex; align-items: center; gap: 8px; flex-shrink: 0; }

.btn-cant {
  width: 28px;
  height: 28px;
  border-radius: 50%;
  border: 1px solid #dadce0;
  background: white;
  color: #3c4043;
  font-size: 16px;
  line-height: 1;
  cursor: pointer;
}

.btn-cant:hover:not(:disabled) { background: #1a73e8; border-color: #1a73e8; color: white; }
.btn-cant:disabled { opacity: 0.4; cursor: not-allowed; }

.cant-valor { min-width: 18px; text-align: center; font-weight: 700; font-size: 14px; }

.selector-total {
  margin-top: 8px;
  font-size: 13px;
  color: #3c4043;
}
</style>
