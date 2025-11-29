# Control Financiero Personal

Sistema completo de gestión financiera con frontend web (React), aplicación móvil (Flutter) y backend (NestJS).

## 🚀 Características

### Frontend Web
- ✅ Dashboard interactivo con gráficos (ECharts)
- ✅ Gestión completa de gastos e ingresos
- ✅ Transacciones recurrentes (suscripciones, salarios)
- ✅ Presupuestos por categoría con visualización vs gastos reales
- ✅ Metas de ahorro con depósitos y retiros
- ✅ Gestión de categorías personalizadas
- ✅ Proyecciones financieras futuras
- ✅ Filtros por fecha (mensual)
- ✅ Modo oscuro

### Aplicación Móvil (Flutter)
- ✅ Dashboard con métricas en tiempo real
- ✅ Navegación entre secciones (gastos, ingresos, presupuestos, ahorros)
- ✅ Formularios completos con soporte de recurrencia
- ✅ Filtros por categoría y fecha
- ✅ Eliminación con deslizamiento (swipe to delete)
- ✅ Gestión de categorías personalizadas
- ✅ Gráficos y visualizaciones
- ✅ Interfaz Material Design 3

### Backend (NestJS)
- ✅ API RESTful completa
- ✅ Base de datos PostgreSQL con TypeORM
- ✅ Validación de datos con class-validator
- ✅ CRUD para todas las entidades
- ✅ Sistema de categorías personalizable
- ✅ Cron jobs para transacciones recurrentes
- ✅ CORS configurado

## 📦 Estructura del Proyecto

```
test-antigravity/
├── backend/          # Backend NestJS
│   ├── src/
│   │   ├── budgets/
│   │   ├── categories/
│   │   ├── expenses/
│   │   ├── incomes/
│   │   └── savings/
│   └── package.json
├── frontend/         # Frontend React + Vite
│   ├── src/
│   │   ├── components/
│   │   ├── features/
│   │   └── lib/
│   └── package.json
├── mobile/          # App Flutter
│   ├── lib/
│   │   ├── core/
│   │   ├── features/
│   │   └── shared/
│   └── pubspec.yaml
└── docker-compose.yml
```

## 🛠️ Tecnologías

### Backend
- NestJS 11
- TypeORM
- PostgreSQL
- Class Validator
- @nestjs/schedule (cron jobs)

### Frontend Web
- React 19
- TypeScript
- Vite
- TailwindCSS 4
- ECharts (gráficos)
- Axios
- Sonner (notificaciones)

### Mobile
- Flutter 3.10+
- Provider (state management)
- Go Router (navegación)
- FL Chart (gráficos)
- Lucide Icons
- intl (internacionalización)

## 🚀 Instalación y Ejecución

### Requisitos Previos
- Node.js 18+
- PostgreSQL 15+
- Flutter 3.10+
- Docker (opcional)

### Backend

```bash
cd backend
npm install
cp .env.example .env
# Configurar variables de entorno en .env
npm run start:dev
```

### Frontend Web

```bash
cd frontend
npm install
cp .env.example .env
# Configurar VITE_API_URL en .env
npm run dev
```

### Mobile

```bash
cd mobile
flutter pub get
cp .env.example .env
# Configurar API_URL en .env
flutter run
```

### Docker (Alternativa)

```bash
docker-compose up -d
```

## 📝 Variables de Entorno

### Backend (.env)
```env
DB_HOST=localhost
DB_PORT=5432
DB_USERNAME=postgres
DB_PASSWORD=postgres
DB_DATABASE=financial_control
PORT=3000
```

### Frontend (.env)
```env
VITE_API_URL=http://localhost:3000
```

### Mobile (.env)
```env
API_URL=http://localhost:3000
```

## 🎯 Funcionalidades Clave

### Transacciones Recurrentes
- Configurar gastos/ingresos recurrentes con frecuencia (diaria, semanal, mensual, anual)
- Ejecución automática mediante cron jobs
- Gestión centralizada de suscripciones

### Presupuestos Inteligentes
- Definir presupuestos por categoría
- Comparación automática vs gastos reales
- Proyección incluyendo transacciones recurrentes futuras

### Metas de Ahorro
- Crear metas con objetivo y plazo
- Depósitos y retiros desde el balance principal
- Visualización de progreso con barra de progreso

### Proyecciones Financieras
- Estimación de ingresos y gastos futuros (3, 6, 12 meses)
- Basado en transacciones recurrentes configuradas
- Vista mensual detallada con eventos

## 🔐 API Endpoints

### Gastos
- `GET /expenses` - Listar todos
- `POST /expenses` - Crear gasto
- `DELETE /expenses/:id` - Eliminar gasto
- `GET /expenses/recurring` - Listar recurrentes
- `PATCH /expenses/:id/stop-recurrence` - Detener recurrencia

### Ingresos
- `GET /incomes` - Listar todos
- `POST /incomes` - Crear ingreso
- `DELETE /incomes/:id` - Eliminar ingreso
- `GET /incomes/recurring` - Listar recurrentes
- `PATCH /incomes/:id/stop-recurrence` - Detener recurrencia

### Presupuestos
- `GET /budgets` - Listar todos
- `POST /budgets` - Crear presupuesto
- `DELETE /budgets/:id` - Eliminar presupuesto

### Ahorros
- `GET /savings` - Listar metas
- `POST /savings` - Crear meta
- `PATCH /savings/:id` - Actualizar meta (depósitos/retiros)
- `DELETE /savings/:id` - Eliminar meta

### Categorías
- `GET /categories` - Listar todas
- `POST /categories` - Crear categoría
- `DELETE /categories/:id` - Eliminar categoría

## 📱 Capturas de Pantalla

### Web
- Dashboard con gráficos de pastel, barras y flujo de dinero
- Gestión de transacciones con filtros
- Proyecciones financieras interactivas

### Mobile
- Dashboard con tarjetas de resumen
- Listas con swipe-to-delete
- Formularios completos con validación
- Navegación fluida con bottom navigation

## 🤝 Contribución

Las contribuciones son bienvenidas. Por favor:
1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## 📄 Licencia

Este proyecto es de código abierto y está disponible bajo la licencia MIT.

## 🐛 Reporte de Bugs

Si encuentras un bug, por favor abre un issue con:
- Descripción del problema
- Pasos para reproducir
- Comportamiento esperado vs actual
- Screenshots (si aplica)
- Entorno (SO, versión de navegador, etc.)

## 🎓 Mejoras Implementadas

### Backend
- ✅ DTOs tipados con validación completa
- ✅ Manejo de errores centralizado
- ✅ Cron jobs para automatización
- ✅ Relaciones TypeORM optimizadas

### Frontend Web
- ✅ Componentes reutilizables y modularizados
- ✅ Custom hooks para lógica de negocio
- ✅ Gestión de estado optimizada
- ✅ UX mejorada con confirmaciones y feedback

### Mobile
- ✅ Arquitectura limpia con separación de capas
- ✅ State management con Provider
- ✅ Navegación declarativa con Go Router
- ✅ Modelos tipados y serializables
- ✅ UI responsive y consistente

## 📞 Contacto

Para consultas, sugerencias o colaboraciones, contacta al equipo de desarrollo.

---

Desarrollado con ❤️ usando React, Flutter y NestJS
