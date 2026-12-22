# SAPRO — Sistema de Administración de Proyectos

Sistema web Full Stack diseñado para centralizar la gestión operativa, financiera y documental de proyectos tecnológicos (desarrollado para **CITS**, empresa de infraestructura de servidores, almacenamiento y ciberseguridad).

## Características principales

- **Dashboard interactivo:** Métricas en tiempo real y visualizaciones gráficas con **Recharts** y bitácora de actividad reciente.
- **Gestión integral de módulos:** Proyectos, Clientes, Ingresos, Gastos, Comisiones, Suscripciones, Catálogos y Usuarios.
- **Control de acceso basado en roles (RBAC):** Autenticación con tokens, roles de administrador y usuario regular, y auditoría de actividad.
- **Gestión documental y reportes:** Carga de archivos adjuntos en servidor (**Multer**), generación automatizada de reportes en **PDF** (**jsPDF + AutoTable**) y notificaciones por correo (**Nodemailer**).

## Stack tecnológico

- **Frontend:** React 19, TypeScript, Vite, Recharts, jsPDF, Lucide React
- **Backend:** Node.js, Express (API REST), Multer, Nodemailer
- **Base de Datos:** PostgreSQL (`pg`) con scripts de instalación y migraciones SQL

## Estructura del proyecto

```text
SAPRO/
├── client/          # Aplicación SPA en React + TypeScript + Vite
├── server/          # API REST en Node.js + Express + PostgreSQL
├── sql/             # Scripts de creación de esquema, datos geográficos y migraciones
├── abrir_sapro.sh   # Script de arranque rápido en Linux
└── Abrir_SAPRO.bat  # Script de arranque rápido en Windows
```

## Instalación y ejecución local

1. **Base de datos (PostgreSQL):**
   Crea una base de datos en PostgreSQL y ejecuta los scripts ubicados en `sql/` (`sapro_install.sql`, `geo_data.sql` y `migration_roles_activity.sql`).

2. **Configurar el servidor:**
   ```bash
   cd server
   cp .env.example .env
   # Edita .env con tus credenciales locales de PostgreSQL y SMTP (opcional)
   npm install
   npm start
   ```

3. **Configurar y ejecutar el cliente:**
   ```bash
   cd client
   npm install
   npm run dev
   ```

## Autores

Desarrollado en equipo por **Josué Caleb Acosta Velarde**, **Ángel Eduardo Echeverría Ruelas** y **Kamila Natalia Luzanilla Cruz** — Instituto Tecnológico Superior de Cajeme (ITESCA).
