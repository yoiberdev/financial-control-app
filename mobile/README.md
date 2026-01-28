# Financial Control - Flutter Mobile App

Aplicación móvil de Control Financiero Personal desarrollada en Flutter, equivalente al frontend React.

## 🚀 Características

- **Dashboard** con resumen financiero completo
  - Total de ingresos, gastos, ahorros y balance disponible
  - Gráficos de flujo de dinero (pie chart)
  - Gastos por categoría (donut chart)
  - Presupuesto vs Gastos (bar chart)

- **Gestión de Gastos**
  - Registro de gastos con categoría y fecha
  - Soporte para gastos recurrentes (diario, semanal, mensual, anual)
  - Filtrado por mes/año

- **Gestión de Ingresos**
  - Registro de ingresos con fuente y fecha
  - Soporte para ingresos recurrentes
  - Múltiples fuentes: Salario, Freelance, Inversión, Regalo, Venta, Otros

- **Presupuestos**
  - Definición de límites por categoría
  - Seguimiento visual del progreso
  - Alertas de presupuesto excedido

- **Metas de Ahorro**
  - Creación de metas con objetivo y fecha límite
  - Depósitos y retiros
  - Barra de progreso visual

- **Categorías**
  - Gestión de categorías personalizadas
  - Selector de colores

- **Proyecciones**
  - Proyección de ingresos/gastos recurrentes
  - Visualización a 3, 6 o 12 meses

- **Suscripciones**
  - Gestión centralizada de gastos/ingresos recurrentes
  - Cancelación de recurrencias

## 📁 Estructura del Proyecto

```
lib/
├── core/
│   ├── api/
│   │   ├── api_client.dart       # Cliente HTTP con Dio
│   │   └── api_response.dart     # Modelo de respuesta API
│   ├── constants/
│   │   ├── api_endpoints.dart    # Endpoints del backend
│   │   └── enums.dart            # Enumeraciones globales
│   ├── theme/
│   │   └── app_theme.dart        # Tema claro/oscuro
│   └── utils/
│       └── formatters.dart       # Formateo de moneda y fechas
├── features/
│   ├── expenses/
│   │   ├── data/
│   │   │   ├── models/           # ExpenseModel, DTOs
│   │   │   └── repositories/     # ExpenseRepository
│   │   └── presentation/
│   │       ├── providers/        # Riverpod providers
│   │       ├── screens/          # RecurringManagerScreen
│   │       └── widgets/          # ExpenseForm, ExpenseList
│   ├── incomes/
│   │   └── (misma estructura)
│   ├── budgets/
│   │   └── (misma estructura)
│   ├── savings/
│   │   └── (misma estructura)
│   ├── categories/
│   │   └── (misma estructura)
│   ├── dashboard/
│   │   └── presentation/widgets/ # DashboardWidget con gráficos
│   ├── projections/
│   │   └── presentation/screens/ # ProjectionsScreen
│   └── home/
│       └── presentation/screens/ # HomeScreen (pantalla principal)
├── shared/
│   ├── providers/
│   │   └── app_providers.dart    # Providers globales
│   └── widgets/
│       ├── confirm_dialog.dart   # Diálogo de confirmación
│       ├── date_filter.dart      # Filtro de fecha
│       ├── loading_widget.dart   # Widgets de carga/error/vacío
│       └── summary_card.dart     # Tarjeta de resumen
└── main.dart
```

## 🛠️ Dependencias

| Paquete | Uso |
|---------|-----|
| `dio` | Cliente HTTP |
| `flutter_riverpod` | Estado global |
| `fl_chart` | Gráficos |
| `intl` | Formato de fechas |
| `lucide_icons` | Iconos |
| `toastification` | Notificaciones |
| `equatable` | Comparación de objetos |

## ⚙️ Configuración

### 1. Instalar dependencias
```bash
cd mobile
flutter pub get
```

### 2. Configurar URL del backend

Edita `lib/core/api/api_client.dart`:

```dart
// Para emulador Android
static const String baseUrl = 'http://10.0.2.2:3000/api';

// Para iOS Simulator / Desktop
static const String baseUrl = 'http://localhost:3000/api';

// Para dispositivo físico
static const String baseUrl = 'http://TU_IP_LOCAL:3000/api';
```

### 3. Ejecutar la aplicación
```bash
flutter run
```

## 📱 Pantallas

### Dashboard
- Vista general con tarjetas de resumen
- Gráficos interactivos
- Filtro por mes/año

### Registrar
- Formularios colapsables para:
  - Gastos
  - Ingresos
  - Presupuestos
  - Metas de ahorro

### Historial
- Lista de todas las transacciones
- Metas de ahorro con progreso
- Presupuestos con barra de progreso

## 🎨 Temas

La aplicación soporta tema claro y oscuro automáticamente según la configuración del sistema.

## 🔗 Conexión con Backend

La aplicación se conecta al mismo backend NestJS que el frontend React:

- `GET /api/expenses` - Obtener gastos
- `POST /api/expenses` - Crear gasto
- `PATCH /api/expenses/:id` - Actualizar gasto
- `DELETE /api/expenses/:id` - Eliminar gasto
- `GET /api/expenses/recurring` - Gastos recurrentes
- (Endpoints similares para incomes, budgets, savings, categories)

## 📝 Notas

- Los modelos y DTOs coinciden exactamente con los tipos del frontend React
- La arquitectura sigue el patrón Feature-First con Clean Architecture simplificada
- Riverpod se usa para manejo de estado reactivo
- Los gráficos usan fl_chart para visualizaciones similares a ECharts

## 🚀 Próximos pasos

- [ ] Autenticación de usuarios
- [ ] Sincronización offline
- [ ] Notificaciones push
- [ ] Exportación de reportes
- [ ] Tests unitarios y de integración
