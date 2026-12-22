import { createContext, useContext, useState, useEffect, useCallback, ReactNode } from 'react'
import { FileText, CheckCircle, MessageSquare, UserPlus, Clock, DollarSign, AlertCircle, LucideIcon } from 'lucide-react'

export type ActivityIconType = 'file' | 'check' | 'message' | 'user' | 'clock' | 'dollar' | 'alert'

export interface ActivityItem {
    id: number
    user: string
    action: string
    target: string
    time: string
    timestamp: number
    iconType: ActivityIconType
    color: string
    bgColor: string
}

export const iconMap: Record<string, LucideIcon> = {
    file:    FileText,
    check:   CheckCircle,
    message: MessageSquare,
    user:    UserPlus,
    clock:   Clock,
    dollar:  DollarSign,
    alert:   AlertCircle
}

const ICON_STYLES: Record<ActivityIconType, { color: string; bgColor: string }> = {
    file:    { color: '#3b82f6', bgColor: 'rgba(59, 130, 246, 0.1)' },
    check:   { color: '#10b981', bgColor: 'rgba(16, 185, 129, 0.1)' },
    message: { color: '#f59e0b', bgColor: 'rgba(245, 158, 11, 0.1)'  },
    user:    { color: '#8b5cf6', bgColor: 'rgba(139, 92, 246, 0.1)'  },
    clock:   { color: '#6b7280', bgColor: 'rgba(107, 114, 128, 0.1)' },
    dollar:  { color: '#10b981', bgColor: 'rgba(16, 185, 129, 0.1)'  },
    alert:   { color: '#ef4444', bgColor: 'rgba(239, 68, 68, 0.1)'   }
}

export interface RecentActivityContextType {
    activities: ActivityItem[]
    addActivity: (activity: Omit<ActivityItem, 'id' | 'timestamp' | 'time'>) => void
    getIconComponent: (type: string) => LucideIcon
    refreshActivities: () => void
}

interface RecentActivityProviderProps {
    children: ReactNode
    token: string
    userName: string
}

const RecentActivityContext = createContext<RecentActivityContextType | undefined>(undefined)

function timeAgo(timestamp: number) {
    const seconds = Math.floor((Date.now() - timestamp) / 1000)
    if (seconds < 60)  return 'Justo ahora'
    const minutes = Math.floor(seconds / 60)
    if (minutes < 60)  return `hace ${minutes} minuto${minutes !== 1 ? 's' : ''}`
    const hours = Math.floor(minutes / 60)
    if (hours < 24)    return `hace ${hours} hora${hours !== 1 ? 's' : ''}`
    const days = Math.floor(hours / 24)
    if (days < 30)     return `hace ${days} día${days !== 1 ? 's' : ''}`
    const months = Math.floor(days / 30)
    return `hace ${months} mes${months !== 1 ? 'es' : ''}`
}

// Convierte una fila del backend al formato ActivityItem del frontend
function rowToItem(r: { id: number; usuario: string; accion: string; objetivo: string | null; tipo: string; timestamp: number }): ActivityItem {
    const iconType = (r.tipo as ActivityIconType) in ICON_STYLES ? (r.tipo as ActivityIconType) : 'clock'
    const style = ICON_STYLES[iconType]
    return {
        id: r.id,
        user: r.usuario,
        action: r.accion,
        target: r.objetivo || '',
        timestamp: Number(r.timestamp),
        time: timeAgo(Number(r.timestamp)),
        iconType,
        color: style.color,
        bgColor: style.bgColor
    }
}

export const RecentActivityProvider = ({ children, token, userName }: RecentActivityProviderProps) => {
    const [activities, setActivities] = useState<ActivityItem[]>([])
    const headers = { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' }

    const refreshActivities = useCallback(async () => {
        try {
            const res = await fetch('/api/actividad', { headers })
            if (!res.ok) return
            const rows = await res.json()
            setActivities(rows.map(rowToItem))
        } catch { /* ignorar errores de red */ }
    }, [token])

    // Carga inicial al montar
    useEffect(() => {
        refreshActivities()
    }, [refreshActivities])

    // Actualiza los "hace X tiempo" cada minuto
    useEffect(() => {
        const interval = setInterval(() => {
            setActivities(prev => prev.map(a => ({ ...a, time: timeAgo(a.timestamp) })))
        }, 60_000)
        return () => clearInterval(interval)
    }, [])

    const addActivity = useCallback(async (newActivity: Omit<ActivityItem, 'id' | 'timestamp' | 'time'>) => {
        // Actualización optimista inmediata
        const optimistic: ActivityItem = {
            ...newActivity,
            id: Date.now(),
            timestamp: Date.now(),
            time: 'Justo ahora'
        }
        setActivities(prev => [optimistic, ...prev].slice(0, 20))

        // Persistir en el backend
        try {
            await fetch('/api/actividad', {
                method: 'POST',
                headers,
                body: JSON.stringify({
                    accion: newActivity.action,
                    objetivo: newActivity.target,
                    tipo: newActivity.iconType
                })
            })
            // Refrescar desde el backend para tener el ID real
            await refreshActivities()
        } catch { /* fallo silencioso: el optimista ya se mostró */ }
    }, [token, userName, refreshActivities])

    const getIconComponent = (type: string) => iconMap[type] || Clock

    return (
        <RecentActivityContext.Provider value={{ activities, addActivity, getIconComponent, refreshActivities }}>
            {children}
        </RecentActivityContext.Provider>
    )
}

export const useRecentActivity = () => {
    const context = useContext(RecentActivityContext)
    if (context === undefined) {
        throw new Error('useRecentActivity must be used within a RecentActivityProvider')
    }
    return context
}
