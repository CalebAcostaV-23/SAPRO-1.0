import { useState, useEffect } from 'react'
import Login from './pages/Login.tsx'
import Dashboard from './pages/Dashboard.tsx'

import { RecentActivityProvider } from './context/RecentActivityContext'

function App() {
    const [token, setToken] = useState<string | null>(null)
    const [user,  setUser]  = useState<string>('')
    const [rol,   setRol]   = useState<string>('colaborador')

    useEffect(() => {
        const savedToken = sessionStorage.getItem('sapro_token')
        const savedUser  = sessionStorage.getItem('sapro_user')
        if (savedToken) {
            fetch('/api/verify-token', { headers: { 'Authorization': `Bearer ${savedToken}` } })
                .then(res => {
                    if (res.ok) return res.json()
                    throw new Error('token inválido')
                })
                .then(data => {
                    setToken(savedToken)
                    setUser(savedUser || 'Admin')
                    setRol(data.rol || sessionStorage.getItem('sapro_rol') || 'colaborador')
                })
                .catch(() => {
                    sessionStorage.removeItem('sapro_token')
                    sessionStorage.removeItem('sapro_user')
                    sessionStorage.removeItem('sapro_rol')
                })
        }
    }, [])

    const handleLogin = (newToken: string, userName: string, userRol: string) => {
        setToken(newToken)
        setUser(userName)
        setRol(userRol)
        sessionStorage.setItem('sapro_token', newToken)
        sessionStorage.setItem('sapro_user',  userName)
        sessionStorage.setItem('sapro_rol',   userRol)
    }

    const handleLogout = () => {
        if (token) {
            fetch('/api/logout', {
                method: 'POST',
                headers: { 'Authorization': `Bearer ${token}` }
            })
        }
        setToken(null)
        setUser('')
        setRol('colaborador')
        sessionStorage.removeItem('sapro_token')
        sessionStorage.removeItem('sapro_user')
        sessionStorage.removeItem('sapro_rol')
    }

    if (!token) {
        return <Login onLogin={handleLogin} />
    }

    return (
        <RecentActivityProvider token={token} userName={user}>
            <Dashboard token={token} user={user} rol={rol} onLogout={handleLogout} />
        </RecentActivityProvider>
    )
}

export default App
