import { reactive } from 'vue';

const state = reactive({
  usuarioLogueado: false,
  emailUsuario: '',
  usuario:localStorage.getItem('usuario') || '',
  userId: localStorage.getItem('userId') || null,
  servicios: [],
  peluqueros: [],
  modalAbierto: false,
  servicioSeleccionado: null,
  grupoServicios: [], // Variantes del mismo servicio (uno por peluquero que lo ofrece)
  peluqueroSeleccionado: null,
  fechaSeleccionada: null,
  horaSeleccionada: null
});

export const useStore = () => {

  // grupo = todas las filas de `servicios` que comparten nombre (una por
  // cada peluquero que ofrece ese servicio). Se preselecciona la primera
  // (para mostrar nombre/precio de referencia) hasta que el usuario elija
  // peluquero en el paso 1 del modal.
  const abrirModal = (grupo) => {
    const lista = Array.isArray(grupo) ? grupo : [grupo];
    state.grupoServicios = lista;
    state.servicioSeleccionado = lista[0] ?? null;
    state.modalAbierto = true;
  };

  const cerrarSesionLimpiar = () => {
    state.usuarioLogueado = false;
    state.userId = null;
    state.emailUsuario = '';
    localStorage.removeItem('userId');
    localStorage.removeItem('emailUsuario');
    localStorage.removeItem('usuarioLogueado');
    localStorage.removeItem('user_session');   // main.js restaura el login desde aquí al recargar
  };

  const cerrarModal = () => {
    state.modalAbierto = false;
    state.peluqueroSeleccionado = null;
    state.fechaSeleccionada = null;
    state.horaSeleccionada = null;
  };

  const setUsuarioLogueado = (logado, email = '', usuario = '',id = null) => {
    state.usuarioLogueado = logado;
    state.userEmail = email;
    state.userId = id;
    state.usuario = usuario;


    if (logado) {
      // ESTA LÍNEA ES LA QUE ESCRIBE EN EL DISCO
      localStorage.setItem('user_session', JSON.stringify({ 
        usuarioLogueado: true, 
        email: email,
        id: id,
        usuario: usuario
      }));
      
    } else {
      localStorage.removeItem('user_session');
    }
  };

  const setServicios = (serviciosData) => {
    // state.servicios = serviciosData; // ✅ Ahora es reactivo
    state.servicios = [...serviciosData];
  };

  const setPeluqueros = (peluquerosData) => {
    // state.peluqueros = peluquerosData;
    state.peluqueros = [...peluquerosData];
  };

  return {
    state,
    abrirModal,
    cerrarModal,
    setUsuarioLogueado,
    setServicios,
    setPeluqueros,
    cerrarSesionLimpiar
  };
};
