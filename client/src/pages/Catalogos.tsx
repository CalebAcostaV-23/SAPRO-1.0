// ============================================================
// MÓDULO: Catálogos
// Descripción: Administración de todos los catálogos del sistema
//   (conceptos, formas de pago, estatus, tipos, etc.) y catálogos
//   geográficos (Pais → Estado → Municipio → Ciudad → Direccion).
//   Usa un layout de dos paneles: sidebar con navegación agrupada
//   + panel derecho con tabla y formulario.
// Rutas API:
//   GET/POST/PUT/DELETE /api/catalogos/:key/:id  → catálogos simples
//   GET/POST/PUT/DELETE /api/geo/:nivel/:id      → catálogos geográficos
// ============================================================

import { useState, useEffect, useCallback } from 'react'

// ── Interfaces catálogos simples ─────────────────────────────
interface CatalogItem { id: number; nombre: string; duracion?: number; precio?: number }
type CatalogKey = string
interface CatalogDef { key: CatalogKey; label: string; extra?: 'tipo-suscripcion' }

// ── Interfaces catálogos geográficos ─────────────────────────
interface GeoSimpleItem { id: number; nombre: string; parentId?: number; parentNombre?: string }
interface GeoDirItem    { id: number; calle: string; numero: string; colonia: string; ciudadId: number; ciudadNombre?: string }
type GeoAnyItem = GeoSimpleItem | GeoDirItem

interface GeoAllData {
  paises:     GeoSimpleItem[]
  estados:    GeoSimpleItem[]
  municipios: GeoSimpleItem[]
  ciudades:   GeoSimpleItem[]
  direcciones: GeoDirItem[]
}

// ── Grupos del sidebar ───────────────────────────────────────
const GROUPS: { label: string; catalogs: CatalogDef[] }[] = [
  {
    label: 'Gastos',
    catalogs: [
      { key: 'concepto-gasto',  label: 'Conceptos de Gasto' },
      { key: 'forma-gasto',     label: 'Formas de Pago (Gasto)' },
      { key: 'estatus-gasto',   label: 'Estatus de Gasto' },
    ],
  },
  {
    label: 'Ingresos',
    catalogs: [
      { key: 'concepto-ingreso', label: 'Conceptos de Ingreso' },
      { key: 'forma-ingreso',    label: 'Formas de Pago (Ingreso)' },
      { key: 'estatus-ingreso',  label: 'Estatus de Ingreso' },
    ],
  },
  {
    label: 'Proyectos',
    catalogs: [
      { key: 'estado-proyecto', label: 'Estados de Proyecto' },
      { key: 'puesto-proyecto', label: 'Puestos en Proyecto' },
    ],
  },
  {
    label: 'Clientes',
    catalogs: [
      { key: 'tipo-cliente', label: 'Tipos de Cliente' },
    ],
  },
  {
    label: 'Otros',
    catalogs: [
      { key: 'tipo-documento',      label: 'Tipos de Documento' },
      { key: 'proveedor',           label: 'Proveedores' },
      { key: 'estatus-suscripcion', label: 'Estatus de Suscripción' },
      { key: 'tipo-suscripcion',    label: 'Tipos de Suscripción', extra: 'tipo-suscripcion' },
    ],
  },
  {
    label: 'Direcciones',
    catalogs: [
      { key: 'geo-pais',       label: 'Países' },
      { key: 'geo-estado',     label: 'Estados' },
      { key: 'geo-municipio',  label: 'Municipios' },
      { key: 'geo-ciudad',     label: 'Ciudades' },
      { key: 'geo-direccion',  label: 'Direcciones' },
    ],
  },
]

const ALL_DEFS   = GROUPS.flatMap(g => g.catalogs)
const GEO_KEYS   = ['geo-pais', 'geo-estado', 'geo-municipio', 'geo-ciudad', 'geo-direccion'] as const

interface CatalogosProps { token: string }

const emptyForm    = { nombre: '', duracion: '', precio: '' }
const emptyGeoForm = { nombre: '', parentId: '', calle: '', numero: '', colonia: '' }

// ── Componente principal ─────────────────────────────────────
export default function Catalogos({ token }: CatalogosProps) {

  // ── Estado catálogos simples ─────────────────────────────
  const [activeKey, setActiveKey]       = useState<CatalogKey>('concepto-gasto')
  const [data, setData]                 = useState<Record<string, CatalogItem[]>>({})
  const [loading, setLoading]           = useState(true)
  const [editItem, setEditItem]         = useState<CatalogItem | null>(null)
  const [showForm, setShowForm]         = useState(false)
  const [form, setForm]                 = useState(emptyForm)
  const [saving, setSaving]             = useState(false)
  const [error, setError]               = useState('')
  const [deleteTarget, setDeleteTarget] = useState<{ id: number; nombre: string } | null>(null)
  const [deleting, setDeleting]         = useState(false)
  const [notif, setNotif]               = useState<{ msg: string; type: 'success' | 'error' } | null>(null)

  // ── Estado catálogos geográficos ─────────────────────────
  const [geoAll, setGeoAll]             = useState<GeoAllData>({ paises: [], estados: [], municipios: [], ciudades: [], direcciones: [] })
  const [geoLoaded, setGeoLoaded]       = useState(false)
  const [geoForm, setGeoForm]           = useState(emptyGeoForm)
  const [editGeoItem, setEditGeoItem]   = useState<GeoAnyItem | null>(null)

  const headers = { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' }

  // ── Detectar si el catálogo activo es geográfico ─────────
  const isGeo      = (GEO_KEYS as readonly string[]).includes(activeKey)
  const geoNivel   = activeKey.replace('geo-', '')   // 'pais', 'estado', 'municipio', 'ciudad', 'direccion'
  const isDir      = activeKey === 'geo-direccion'
  const isSpecial  = activeKey === 'tipo-suscripcion'
  const activeDef  = ALL_DEFS.find(d => d.key === activeKey)!

  // ── Ítems del catálogo geográfico activo ─────────────────
  const geoItems: GeoAnyItem[] = ({
    'geo-pais':       geoAll.paises,
    'geo-estado':     geoAll.estados,
    'geo-municipio':  geoAll.municipios,
    'geo-ciudad':     geoAll.ciudades,
    'geo-direccion':  geoAll.direcciones,
  } as Record<string, GeoAnyItem[]>)[activeKey] || []

  // ── Opciones del selector padre en el formulario geo ────
  const geoParentConfig = ({
    'geo-estado':    { label: 'País',      options: geoAll.paises     },
    'geo-municipio': { label: 'Estado',    options: geoAll.estados    },
    'geo-ciudad':    { label: 'Municipio', options: geoAll.municipios },
    'geo-direccion': { label: 'Ciudad',    options: geoAll.ciudades   },
  } as Record<string, { label: string; options: GeoSimpleItem[] } | undefined>)[activeKey]

  // Cuenta por key para el sidebar
  const getGeoCount = (key: string) => ({
    'geo-pais':      geoAll.paises.length,
    'geo-estado':    geoAll.estados.length,
    'geo-municipio': geoAll.municipios.length,
    'geo-ciudad':    geoAll.ciudades.length,
    'geo-direccion': geoAll.direcciones.length,
  } as Record<string, number>)[key] ?? 0

  // ── Notificación temporal ────────────────────────────────
  const showNotif = (msg: string, type: 'success' | 'error' = 'success') => {
    setNotif({ msg, type })
    setTimeout(() => setNotif(null), 3000)
  }

  // ── Cargar catálogos simples ─────────────────────────────
  useEffect(() => {
    fetch('/api/catalogos', { headers })
      .then(r => r.ok ? r.json() : {})
      .then(d => setData(d))
      .finally(() => setLoading(false))
  }, [])

  // ── Cargar datos geográficos ─────────────────────────────
  const loadGeoData = useCallback(() => {
    fetch('/api/geo', { headers })
      .then(r => r.ok ? r.json() : {} as Partial<GeoAllData>)
      .then((d: Partial<GeoAllData>) => {
        setGeoAll({
          paises:      d.paises      || [],
          estados:     d.estados     || [],
          municipios:  d.municipios  || [],
          ciudades:    d.ciudades    || [],
          direcciones: d.direcciones || [],
        })
        setGeoLoaded(true)
      })
  }, [token])

  useEffect(() => {
    if (isGeo && !geoLoaded) loadGeoData()
  }, [isGeo, geoLoaded, loadGeoData])

  // ── Helpers para cerrar formulario ───────────────────────
  const closeForm = () => { setShowForm(false); setError(''); setEditItem(null); setEditGeoItem(null) }

  // ────────────────────────────────────────────────────────
  // CATÁLOGOS SIMPLES — CRUD
  // ────────────────────────────────────────────────────────
  const openCreate = () => {
    setEditItem(null)
    setForm(emptyForm)
    setError('')
    setShowForm(true)
  }

  const openEdit = (item: CatalogItem) => {
    setEditItem(item)
    setForm({ nombre: item.nombre, duracion: item.duracion?.toString() || '', precio: item.precio?.toString() || '' })
    setError('')
    setShowForm(true)
  }

  const handleSave = async () => {
    if (!form.nombre.trim()) { setError('El nombre es requerido'); return }
    if (isSpecial && (!form.duracion || !form.precio)) { setError('Duración y precio son requeridos'); return }
    setSaving(true); setError('')
    try {
      const body: Record<string, unknown> = { nombre: form.nombre.trim() }
      if (isSpecial) { body.duracion = Number(form.duracion); body.precio = Number(form.precio) }
      const res = editItem
        ? await fetch(`/api/catalogos/${activeKey}/${editItem.id}`, { method: 'PUT',  headers, body: JSON.stringify(body) })
        : await fetch(`/api/catalogos/${activeKey}`,               { method: 'POST', headers, body: JSON.stringify(body) })
      if (!res.ok) { const d = await res.json(); throw new Error(d.error || 'Error') }
      if (editItem) {
        setData(prev => ({ ...prev, [activeKey]: prev[activeKey].map(i => i.id === editItem.id ? { ...i, ...body } as CatalogItem : i) }))
        showNotif('Registro actualizado')
      } else {
        const created = await res.json()
        setData(prev => ({ ...prev, [activeKey]: [...(prev[activeKey] || []), created].sort((a, b) => a.nombre.localeCompare(b.nombre)) }))
        showNotif('Registro creado')
      }
      closeForm()
    } catch (e) { setError(e instanceof Error ? e.message : 'Error al guardar') }
    finally { setSaving(false) }
  }

  const handleDelete = async () => {
    if (!deleteTarget) return
    setDeleting(true)
    try {
      const url = isGeo
        ? `/api/geo/${geoNivel}/${deleteTarget.id}`
        : `/api/catalogos/${activeKey}/${deleteTarget.id}`
      const res = await fetch(url, { method: 'DELETE', headers })
      if (!res.ok) { const d = await res.json(); throw new Error(d.error || 'Error') }
      if (isGeo) {
        loadGeoData()
      } else {
        setData(prev => ({ ...prev, [activeKey]: prev[activeKey].filter(i => i.id !== deleteTarget.id) }))
      }
      setDeleteTarget(null)
      closeForm()
      showNotif('Registro eliminado')
    } catch (e) { showNotif(e instanceof Error ? e.message : 'Error al eliminar', 'error') }
    finally { setDeleting(false) }
  }

  // ────────────────────────────────────────────────────────
  // CATÁLOGOS GEOGRÁFICOS — CRUD
  // ────────────────────────────────────────────────────────
  const openGeoCreate = () => {
    setEditGeoItem(null)
    setGeoForm(emptyGeoForm)
    setError('')
    setShowForm(true)
  }

  const openGeoEdit = (item: GeoAnyItem) => {
    setEditGeoItem(item)
    if (isDir) {
      const d = item as GeoDirItem
      setGeoForm({ nombre: '', parentId: String(d.ciudadId), calle: d.calle, numero: d.numero, colonia: d.colonia })
    } else {
      const s = item as GeoSimpleItem
      setGeoForm({ nombre: s.nombre, parentId: String(s.parentId ?? ''), calle: '', numero: '', colonia: '' })
    }
    setError('')
    setShowForm(true)
  }

  const handleGeoSave = async () => {
    if (isDir) {
      if (!geoForm.calle.trim() || !geoForm.numero.trim() || !geoForm.colonia.trim())
        { setError('Calle, número y colonia son requeridos'); return }
      if (!geoForm.parentId) { setError('La ciudad es requerida'); return }
    } else {
      if (!geoForm.nombre.trim()) { setError('El nombre es requerido'); return }
      if (geoParentConfig && !geoForm.parentId) { setError(`${geoParentConfig.label} es requerido`); return }
    }
    setSaving(true); setError('')
    try {
      let body: Record<string, unknown>
      if (isDir) {
        body = { calle: geoForm.calle.trim(), numero: geoForm.numero.trim(), colonia: geoForm.colonia.trim(), ciudadId: Number(geoForm.parentId) }
      } else {
        body = { nombre: geoForm.nombre.trim() }
        if (geoParentConfig) body.parentId = Number(geoForm.parentId)
      }
      const url = editGeoItem
        ? `/api/geo/${geoNivel}/${(editGeoItem as GeoAnyItem & { id: number }).id}`
        : `/api/geo/${geoNivel}`
      const res = await fetch(url, { method: editGeoItem ? 'PUT' : 'POST', headers, body: JSON.stringify(body) })
      if (!res.ok) { const d = await res.json(); throw new Error(d.error || 'Error') }
      loadGeoData()
      showNotif(editGeoItem ? 'Registro actualizado' : 'Registro creado')
      closeForm()
    } catch (e) { setError(e instanceof Error ? e.message : 'Error al guardar') }
    finally { setSaving(false) }
  }

  // Etiqueta para mostrar en la tabla y modales de cada item geo
  const getGeoLabel = (item: GeoAnyItem) =>
    'calle' in item
      ? `${(item as GeoDirItem).calle} ${(item as GeoDirItem).numero}, ${(item as GeoDirItem).colonia}`
      : (item as GeoSimpleItem).nombre

  // ── Render ───────────────────────────────────────────────
  const items      = isGeo ? [] : (data[activeKey] || [])  // catálogos simples
  const totalItems = isGeo ? geoItems.length : items.length

  return (
    <div className="fade-in" style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>

      {/* ── Notificación flotante ── */}
      {notif && (
        <div className={`notification ${notif.type}`}>
          {notif.type === 'success' ? '✅' : '❌'} {notif.msg}
        </div>
      )}

      {/* ── Sidebar de navegación agrupada ── */}
      <aside style={{ width: 220, flexShrink: 0 }}>
        {GROUPS.map(g => (
          <div key={g.label} style={{ marginBottom: 20 }}>
            <div style={{ fontSize: '0.7rem', fontWeight: 700, color: 'var(--text-muted)', textTransform: 'uppercase', letterSpacing: '0.08em', marginBottom: 6, paddingLeft: 8 }}>
              {g.label}
            </div>
            {g.catalogs.map(c => {
              const isGeoCat = (GEO_KEYS as readonly string[]).includes(c.key)
              const count    = isGeoCat
                ? (geoLoaded ? getGeoCount(c.key) : undefined)
                : (data[c.key] ? data[c.key].length : undefined)
              return (
                <button
                  key={c.key}
                  onClick={() => { setActiveKey(c.key); closeForm() }}
                  style={{
                    width: '100%', textAlign: 'left', padding: '7px 12px',
                    borderRadius: 6, border: 'none', cursor: 'pointer',
                    background: activeKey === c.key ? '#2563eb' : 'transparent',
                    color: activeKey === c.key ? '#fff' : 'var(--text-primary)',
                    fontSize: '0.85rem', fontWeight: activeKey === c.key ? 600 : 400,
                    marginBottom: 2, transition: 'all 0.12s',
                    display: 'flex', alignItems: 'center', justifyContent: 'space-between'
                  }}
                >
                  <span>{c.label}</span>
                  {count !== undefined && (
                    <span style={{ fontSize: '0.75rem', opacity: 0.75 }}>{count}</span>
                  )}
                </button>
              )
            })}
          </div>
        ))}
      </aside>

      {/* ── Panel principal ── */}
      <div style={{ flex: 1, minWidth: 0 }}>

        {/* Encabezado */}
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: 20 }}>
          <div>
            <h2 style={{ margin: 0, fontSize: '1.1rem', fontWeight: 700 }}>{activeDef?.label}</h2>
            <p style={{ margin: '2px 0 0', fontSize: '0.82rem', color: 'var(--text-muted)' }}>
              {totalItems} registro{totalItems !== 1 ? 's' : ''}
            </p>
          </div>
          <button className="action-btn primary" onClick={isGeo ? openGeoCreate : openCreate}>
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/>
            </svg>
            Agregar
          </button>
        </div>

        {/* ── Formulario ── */}
        {showForm && (
          <div className="form-card fade-in" style={{ marginBottom: 20 }}>
            <h4 style={{ margin: '0 0 14px' }}>{(isGeo ? editGeoItem : editItem) ? 'Editar registro' : 'Nuevo registro'}</h4>
            {error && <div style={{ color: 'var(--error)', fontSize: '0.85rem', marginBottom: 10 }}>{error}</div>}

            {isGeo ? (
              /* ── Formulario geográfico ── */
              <div style={{ display: 'flex', gap: 12, flexWrap: 'wrap', alignItems: 'flex-end' }}>

                {/* Selector padre (Estado necesita País, Municipio→Estado, etc.) */}
                {geoParentConfig && (
                  <div className="form-group" style={{ flex: 1, minWidth: 160, marginBottom: 0 }}>
                    <label>{geoParentConfig.label} <span style={{ color: 'var(--error)' }}>*</span></label>
                    <select
                      className="modal-input"
                      value={geoForm.parentId}
                      onChange={e => setGeoForm(f => ({ ...f, parentId: e.target.value }))}
                    >
                      <option value="">Seleccionar…</option>
                      {geoParentConfig.options.map(o => (
                        <option key={o.id} value={o.id}>{o.nombre}</option>
                      ))}
                    </select>
                  </div>
                )}

                {isDir ? (
                  /* Dirección: calle, número, colonia */
                  <>
                    <div className="form-group" style={{ flex: 2, minWidth: 180, marginBottom: 0 }}>
                      <label>Calle <span style={{ color: 'var(--error)' }}>*</span></label>
                      <input className="modal-input" type="text" value={geoForm.calle}
                        onChange={e => setGeoForm(f => ({ ...f, calle: e.target.value }))} placeholder="ej. Av. Insurgentes" />
                    </div>
                    <div className="form-group" style={{ flex: 1, minWidth: 90, marginBottom: 0 }}>
                      <label>Número <span style={{ color: 'var(--error)' }}>*</span></label>
                      <input className="modal-input" type="text" value={geoForm.numero}
                        onChange={e => setGeoForm(f => ({ ...f, numero: e.target.value }))} placeholder="ej. 123" />
                    </div>
                    <div className="form-group" style={{ flex: 2, minWidth: 150, marginBottom: 0 }}>
                      <label>Colonia <span style={{ color: 'var(--error)' }}>*</span></label>
                      <input className="modal-input" type="text" value={geoForm.colonia}
                        onChange={e => setGeoForm(f => ({ ...f, colonia: e.target.value }))} placeholder="ej. Centro" />
                    </div>
                  </>
                ) : (
                  /* País, Estado, Municipio, Ciudad: solo nombre */
                  <div className="form-group" style={{ flex: 2, minWidth: 180, marginBottom: 0 }}>
                    <label>Nombre <span style={{ color: 'var(--error)' }}>*</span></label>
                    <input className="modal-input" type="text" value={geoForm.nombre}
                      onChange={e => setGeoForm(f => ({ ...f, nombre: e.target.value }))}
                      placeholder="ej. Nuevo elemento"
                      onKeyDown={e => e.key === 'Enter' && handleGeoSave()} />
                  </div>
                )}

                <div style={{ display: 'flex', gap: 8, marginBottom: 0 }}>
                  <button className="action-btn primary" onClick={handleGeoSave} disabled={saving}>
                    {saving ? 'Guardando...' : editGeoItem ? 'Guardar' : 'Crear'}
                  </button>
                  <button className="action-btn secondary" onClick={closeForm}>Cancelar</button>
                </div>
              </div>
            ) : (
              /* ── Formulario catálogo simple ── */
              <div style={{ display: 'flex', gap: 12, flexWrap: 'wrap', alignItems: 'flex-end' }}>
                <div className="form-group" style={{ flex: 2, minWidth: 180, marginBottom: 0 }}>
                  <label>Nombre <span style={{ color: 'var(--error)' }}>*</span></label>
                  <input className="modal-input" type="text" value={form.nombre}
                    onChange={e => setForm(f => ({ ...f, nombre: e.target.value }))}
                    placeholder={`ej. ${activeKey === 'proveedor' ? 'Dell Technologies' : 'Nuevo elemento'}`}
                    onKeyDown={e => e.key === 'Enter' && handleSave()} />
                </div>
                {isSpecial && (
                  <>
                    <div className="form-group" style={{ flex: 1, minWidth: 100, marginBottom: 0 }}>
                      <label>Duración (días) <span style={{ color: 'var(--error)' }}>*</span></label>
                      <input className="modal-input" type="number" min="1" value={form.duracion}
                        onChange={e => setForm(f => ({ ...f, duracion: e.target.value }))} placeholder="30" />
                    </div>
                    <div className="form-group" style={{ flex: 1, minWidth: 120, marginBottom: 0 }}>
                      <label>Precio (MXN) <span style={{ color: 'var(--error)' }}>*</span></label>
                      <input className="modal-input" type="number" min="0" step="0.01" value={form.precio}
                        onChange={e => setForm(f => ({ ...f, precio: e.target.value }))} placeholder="999.00" />
                    </div>
                  </>
                )}
                <div style={{ display: 'flex', gap: 8, marginBottom: 0 }}>
                  <button className="action-btn primary" onClick={handleSave} disabled={saving}>
                    {saving ? 'Guardando...' : editItem ? 'Guardar' : 'Crear'}
                  </button>
                  <button className="action-btn secondary" onClick={closeForm}>Cancelar</button>
                </div>
              </div>
            )}
          </div>
        )}

        {/* ── Tabla ── */}
        {loading && !isGeo ? (
          <div style={{ textAlign: 'center', padding: 40, color: 'var(--text-muted)' }}>Cargando...</div>
        ) : (isGeo ? geoItems : items).length === 0 ? (
          <div className="empty-state">
            <svg width="52" height="52" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1">
              <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/>
            </svg>
            <h3>Sin registros</h3>
            <p>Haz clic en "Agregar" para crear el primero</p>
          </div>
        ) : isGeo ? (

          /* ── Tabla geográfica ── */
          <div className="table-container">
            <table className="data-table">
              <thead>
                <tr>
                  <th>#</th>
                  {isDir ? (
                    <>
                      <th>Calle</th>
                      <th>Número</th>
                      <th>Colonia</th>
                      <th>Ciudad</th>
                    </>
                  ) : (
                    <>
                      <th>Nombre</th>
                      {geoParentConfig && <th>{geoParentConfig.label}</th>}
                    </>
                  )}
                  <th style={{ width: 100 }}>Acciones</th>
                </tr>
              </thead>
              <tbody>
                {geoItems.map((item, i) => (
                  <tr key={item.id} className="fade-in">
                    <td style={{ color: 'var(--text-muted)', fontSize: '0.8rem' }}>{i + 1}</td>
                    {isDir ? (
                      <>
                        <td style={{ fontWeight: 500 }}>{(item as GeoDirItem).calle}</td>
                        <td>{(item as GeoDirItem).numero}</td>
                        <td>{(item as GeoDirItem).colonia}</td>
                        <td style={{ color: 'var(--text-muted)', fontSize: '0.85rem' }}>{(item as GeoDirItem).ciudadNombre}</td>
                      </>
                    ) : (
                      <>
                        <td style={{ fontWeight: 500 }}>{(item as GeoSimpleItem).nombre}</td>
                        {geoParentConfig && <td style={{ color: 'var(--text-muted)', fontSize: '0.85rem' }}>{(item as GeoSimpleItem).parentNombre}</td>}
                      </>
                    )}
                    <td>
                      <div className="action-cell">
                        <button className="icon-btn edit" onClick={() => openGeoEdit(item)} title="Editar">
                          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                            <path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/>
                            <path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/>
                          </svg>
                          <span className="btn-label">Editar</span>
                        </button>
                        <button className="icon-btn delete" onClick={() => setDeleteTarget({ id: item.id, nombre: getGeoLabel(item) })} title="Eliminar">
                          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                            <polyline points="3 6 5 6 21 6"/>
                            <path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/>
                          </svg>
                          <span className="btn-label">Eliminar</span>
                        </button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

        ) : (

          /* ── Tabla catálogo simple ── */
          <div className="table-container">
            <table className="data-table">
              <thead>
                <tr>
                  <th>#</th>
                  <th>Nombre</th>
                  {isSpecial && <><th>Duración</th><th>Precio</th></>}
                  <th style={{ width: 100 }}>Acciones</th>
                </tr>
              </thead>
              <tbody>
                {items.map((item, i) => (
                  <tr key={item.id} className="fade-in">
                    <td style={{ color: 'var(--text-muted)', fontSize: '0.8rem' }}>{i + 1}</td>
                    <td style={{ fontWeight: 500 }}>{item.nombre}</td>
                    {isSpecial && (
                      <>
                        <td style={{ fontSize: '0.875rem' }}>{item.duracion} días</td>
                        <td style={{ fontWeight: 600, color: 'var(--accent-primary)' }}>
                          {new Intl.NumberFormat('es-MX', { style: 'currency', currency: 'MXN' }).format(item.precio || 0)}
                        </td>
                      </>
                    )}
                    <td>
                      <div className="action-cell">
                        <button className="icon-btn edit" onClick={() => openEdit(item)} title="Editar">
                          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                            <path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/>
                            <path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/>
                          </svg>
                          <span className="btn-label">Editar</span>
                        </button>
                        <button className="icon-btn delete" onClick={() => setDeleteTarget({ id: item.id, nombre: item.nombre })} title="Eliminar">
                          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                            <polyline points="3 6 5 6 21 6"/>
                            <path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/>
                          </svg>
                          <span className="btn-label">Eliminar</span>
                        </button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>

      {/* ── Modal: Confirmar eliminación ── */}
      {deleteTarget && (
        <div className="modal-overlay" onClick={() => !deleting && setDeleteTarget(null)}>
          <div className="modal-card fade-in" style={{ maxWidth: 380 }} onClick={e => e.stopPropagation()}>
            <h3>Eliminar registro</h3>
            <p style={{ color: 'var(--text-muted)', margin: '12px 0 20px' }}>
              ¿Eliminar <strong>"{deleteTarget.nombre}"</strong>? Si está en uso por otros registros, la operación será rechazada.
            </p>
            <div style={{ display: 'flex', gap: 12 }}>
              <button
                className="action-btn"
                style={{ background: 'var(--error)', color: '#fff' }}
                onClick={handleDelete}
                disabled={deleting}
              >
                {deleting ? 'Eliminando...' : 'Eliminar'}
              </button>
              <button className="action-btn secondary" onClick={() => !deleting && setDeleteTarget(null)}>Cancelar</button>
            </div>
          </div>
        </div>
      )}
    </div>
  )
}
