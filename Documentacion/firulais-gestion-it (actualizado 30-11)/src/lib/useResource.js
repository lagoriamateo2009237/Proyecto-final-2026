import { useCallback, useEffect, useRef, useState } from 'react'

// Carga datos de la API y expone { data, error, loading, reload, setData }.
// `key` cambia cuando cambian los filtros: se vuelve a pedir automáticamente.
// Solo se aplica la respuesta del último pedido: una más vieja que llega tarde no pisa a la nueva.
export function useResource(loader, key = '') {
  const [state, setState] = useState({ data: null, error: null, loading: true })
  const ultimo = useRef(0)

  const reload = useCallback(async () => {
    const pedido = ++ultimo.current
    setState((s) => ({ ...s, loading: true, error: null }))
    try {
      const data = await loader()
      if (pedido === ultimo.current) setState({ data, error: null, loading: false })
    } catch (error) {
      if (pedido === ultimo.current) setState((s) => ({ ...s, error, loading: false }))
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [key])

  useEffect(() => {
    reload()
  }, [reload])

  const setData = (fn) => setState((s) => ({ ...s, data: typeof fn === 'function' ? fn(s.data) : fn }))
  return { ...state, reload, setData }
}
