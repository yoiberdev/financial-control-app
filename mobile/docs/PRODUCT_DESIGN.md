# Control Financiero Personal - Diseño de Producto Mobile

## Mapa de Navegación

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                           APP ENTRY                                         │
│                              │                                              │
│                              ▼                                              │
│                    ┌─────────────────┐                                      │
│                    │   Splash Screen  │                                     │
│                    └────────┬────────┘                                      │
│                              │                                              │
│                              ▼                                              │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │                      BOTTOM TAB NAVIGATOR                             │  │
│  │                                                                       │  │
│  │   🏠 Home    💸 Flujo    ➕ Nuevo    🎯 Metas    ⚙️ Config           │  │
│  │      │          │           │           │           │                 │  │
│  └──────┼──────────┼───────────┼───────────┼───────────┼─────────────────┘  │
│         │          │           │           │           │                    │
│         ▼          ▼           ▼           ▼           ▼                    │
│    ┌────────┐ ┌────────┐ ┌──────────┐ ┌────────┐ ┌──────────┐              │
│    │ Home   │ │ Flujo  │ │ Quick    │ │ Goals  │ │ Settings │              │
│    │ Screen │ │ Screen │ │ Add      │ │ Screen │ │ Screen   │              │
│    └───┬────┘ └───┬────┘ │ (Sheet)  │ └───┬────┘ └────┬─────┘              │
│        │          │      └──────────┘     │           │                    │
│        │          │                       │           │                    │
│        ▼          ▼                       ▼           ▼                    │
│   ┌─────────┐ ┌─────────┐           ┌─────────┐ ┌─────────────┐            │
│   │Projection│ │Transaction│         │ Goal    │ │ Budgets     │            │
│   │ Modal   │ │ Detail  │           │ Detail  │ │ Screen      │            │
│   └─────────┘ └─────────┘           └────┬────┘ ├─────────────┤            │
│                                          │      │ Categories  │            │
│                                          ▼      │ Screen      │            │
│                                    ┌─────────┐  ├─────────────┤            │
│                                    │ Deposit │  │ Recurring   │            │
│                                    │ Sheet   │  │ Manager     │            │
│                                    └─────────┘  └─────────────┘            │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Flujos de Usuario

### Flujo 1: Registro Rápido de Gasto (Principal)

```
┌─────────────────────────────────────────────────────────────┐
│                                                             │
│  CUALQUIER PANTALLA                                         │
│         │                                                   │
│         │ tap ➕                                            │
│         ▼                                                   │
│  ┌─────────────────┐                                        │
│  │  Bottom Sheet   │                                        │
│  │  Quick Add      │                                        │
│  │                 │                                        │
│  │  [Gasto|Ingreso]│ ◄── 1. Seleccionar tipo               │
│  │                 │                                        │
│  │  $ [____]       │ ◄── 2. Ingresar monto                 │
│  │                 │                                        │
│  │  🍔 🚗 🏠 🎮    │ ◄── 3. Tap categoría                  │
│  │                 │                                        │
│  │  [Guardar]      │ ◄── 4. Confirmar                      │
│  └─────────────────┘                                        │
│         │                                                   │
│         │ success                                           │
│         ▼                                                   │
│  ┌─────────────────┐                                        │
│  │  Toast: "Gasto  │                                        │
│  │   registrado"   │                                        │
│  └─────────────────┘                                        │
│         │                                                   │
│         ▼                                                   │
│  PANTALLA ANTERIOR (sin cambios)                            │
│                                                             │
│  ⏱️ Tiempo objetivo: < 5 segundos                           │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

### Flujo 2: Depositar a Meta de Ahorro

```
┌─────────────────────────────────────────────────────────────┐
│                                                             │
│  TAB METAS                                                  │
│         │                                                   │
│         │ tap en meta                                       │
│         ▼                                                   │
│  ┌─────────────────┐                                        │
│  │  Goal Detail    │                                        │
│  │                 │                                        │
│  │  🏖️ Vacaciones  │                                        │
│  │  ████████░░ 75% │                                        │
│  │                 │                                        │
│  │  [+ Depositar]  │ ◄── tap                               │
│  │  [- Retirar]    │                                        │
│  └─────────────────┘                                        │
│         │                                                   │
│         ▼                                                   │
│  ┌─────────────────┐                                        │
│  │  Deposit Sheet  │                                        │
│  │                 │                                        │
│  │  Depositar a:   │                                        │
│  │  🏖️ Vacaciones  │                                        │
│  │                 │                                        │
│  │  $ [____]       │                                        │
│  │                 │                                        │
│  │  Sugerencias:   │                                        │
│  │  $100 $500 $1000│                                        │
│  │                 │                                        │
│  │  [Confirmar]    │                                        │
│  └─────────────────┘                                        │
│         │                                                   │
│         ▼                                                   │
│  ANIMACIÓN: Barra de progreso se actualiza                  │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

### Flujo 3: Ver Proyección Financiera

```
┌─────────────────────────────────────────────────────────────┐
│                                                             │
│  TAB HOME                                                   │
│         │                                                   │
│         │ tap "Ver proyección"                              │
│         ▼                                                   │
│  ┌─────────────────┐                                        │
│  │  Full Screen    │                                        │
│  │  Modal          │                                        │
│  │                 │                                        │
│  │  ← Proyección   │                                        │
│  │                 │                                        │
│  │  Próximos 3 meses                                        │
│  │  [3m] [6m] [12m]│ ◄── Selector de rango                 │
│  │                 │                                        │
│  │  ┌───────────┐  │                                        │
│  │  │ Junio     │  │                                        │
│  │  │ +$800  ✅ │  │                                        │
│  │  └───────────┘  │                                        │
│  │  ┌───────────┐  │                                        │
│  │  │ Julio     │  │                                        │
│  │  │ -$200  ⚠️ │  │ ◄── Alerta visual                     │
│  │  └───────────┘  │                                        │
│  │  ┌───────────┐  │                                        │
│  │  │ Agosto    │  │                                        │
│  │  │ +$600  ✅ │  │                                        │
│  │  └───────────┘  │                                        │
│  └─────────────────┘                                        │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

---

## Wireframes por Pantalla

### 1. Home Screen

```
┌─────────────────────────────────────────┐
│ ≡  Control Financiero      🔔  👤      │ ◄── App Bar
├─────────────────────────────────────────┤
│                                         │
│  ┌─────────────────────────────────┐    │
│  │                                 │    │
│  │      Balance Disponible         │    │
│  │                                 │    │
│  │        $ 12,450.00              │    │ ◄── Hero Card
│  │                                 │    │
│  │    ▲ $2,300 vs mes anterior     │    │
│  │                                 │    │
│  └─────────────────────────────────┘    │
│                                         │
│  ┌───────────────┐ ┌───────────────┐    │
│  │ Ingresos      │ │ Gastos        │    │
│  │               │ │               │    │
│  │ $ 8,500       │ │ $ 6,200       │    │ ◄── Summary Cards
│  │ ▲ 12%         │ │ ▼ 5%          │    │
│  │   🟢          │ │   🔴         │    │
│  └───────────────┘ └───────────────┘    │
│                                         │
│  Presupuesto del mes                    │
│  ┌─────────────────────────────────┐    │
│  │ ████████████░░░░░░░  67%        │    │ ◄── Budget Progress
│  │ $6,200 de $9,200                │    │
│  │                     Ver más →   │    │
│  └─────────────────────────────────┘    │
│                                         │
│  Últimos movimientos                    │
│  ┌─────────────────────────────────┐    │
│  │ 🔴 Uber              -$85.00   │    │
│  │    Hoy, 14:32        Transporte │    │
│  ├─────────────────────────────────┤    │
│  │ 🔴 Supermercado      -$420.00  │    │ ◄── Recent List
│  │    Hoy, 10:15        Comida     │    │
│  ├─────────────────────────────────┤    │
│  │ 🟢 Freelance       +$1,500.00  │    │
│  │    Ayer             Ingreso     │    │
│  └─────────────────────────────────┘    │
│                      Ver todo →         │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │  📊 Ver proyección financiera   │    │ ◄── CTA Button
│  └─────────────────────────────────┘    │
│                                         │
├─────────────────────────────────────────┤
│  🏠      💸       ➕       🎯      ⚙️   │ ◄── Bottom Nav
│ Home   Flujo    Nuevo   Metas   Config │
└─────────────────────────────────────────┘
```

### 2. Flujo Screen (Transacciones)

```
┌─────────────────────────────────────────┐
│ ←  Movimientos              🔍  📅     │ ◄── App Bar con filtros
├─────────────────────────────────────────┤
│                                         │
│  ┌─────────────────────────────────┐    │
│  │ Hoy  │ Semana │ Mes │ Custom    │    │ ◄── Period Pills
│  └─────────────────────────────────┘    │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │ Todos │ Gastos │ Ingresos       │    │ ◄── Type Filter
│  └─────────────────────────────────┘    │
│                                         │
│  Mayo 2024                    -$1,850   │ ◄── Month Header
│  ─────────────────────────────────────  │
│                                         │
│  HOY                                    │
│  ┌─────────────────────────────────┐    │
│  │ 🍔  Restaurante      -$45.00   │    │
│  │     14:32                       │    │
│  ├─────────────────────────────────┤    │
│  │ 🚗  Uber             -$23.50   │    │
│  │     12:15                       │    │
│  ├─────────────────────────────────┤    │
│  │ ☕  Starbucks        -$8.90    │    │
│  │     09:45                       │    │
│  └─────────────────────────────────┘    │
│                                         │
│  AYER                                   │
│  ┌─────────────────────────────────┐    │
│  │ 💼  Salario        +$5,000.00  │    │
│  │     Transferencia               │    │
│  ├─────────────────────────────────┤    │
│  │ 🏠  Renta          -$1,200.00  │    │
│  │     🔁 Recurrente mensual      │    │
│  ├─────────────────────────────────┤    │
│  │ 💡  Luz              -$85.00   │    │
│  │     Servicios                   │    │
│  └─────────────────────────────────┘    │
│                                         │
│  LUNES 20                               │
│  ┌─────────────────────────────────┐    │
│  │ 🛒  Amazon           -$156.00  │    │
│  │     Compras                     │    │
│  └─────────────────────────────────┘    │
│                                         │
│           ▼ Cargar más                  │
│                                         │
├─────────────────────────────────────────┤
│  🏠      💸       ➕       🎯      ⚙️   │
│ Home   Flujo    Nuevo   Metas   Config │
└─────────────────────────────────────────┘
```

### 3. Quick Add (Bottom Sheet)

```
┌─────────────────────────────────────────┐
│                                         │
│  (Pantalla anterior oscurecida)         │
│                                         │
│                                         │
│                                         │
├─────────────────────────────────────────┤
│              ───────                    │ ◄── Drag Handle
│                                         │
│   Nuevo movimiento              ✕      │
│                                         │
│   ┌─────────────┐ ┌─────────────┐       │
│   │             │ │             │       │
│   │   GASTO     │ │  INGRESO    │       │ ◄── Type Toggle
│   │     🔴      │ │     🟢      │       │
│   │  (selected) │ │             │       │
│   └─────────────┘ └─────────────┘       │
│                                         │
│   Monto                                 │
│   ┌─────────────────────────────────┐   │
│   │  $  │      0.00                 │   │ ◄── Amount Input
│   └─────────────────────────────────┘   │
│                                         │
│   Categoría                             │
│   ┌─────┐ ┌─────┐ ┌─────┐ ┌─────┐      │
│   │ 🍔  │ │ 🚗  │ │ 🏠  │ │ 🎮  │      │
│   │Comida│ │Trans│ │Casa │ │Ocio │      │
│   └─────┘ └─────┘ └─────┘ └─────┘      │ ◄── Category Grid
│   ┌─────┐ ┌─────┐ ┌─────┐ ┌─────┐      │
│   │ 💊  │ │ 📱  │ │ 👕  │ │ ➕  │      │
│   │Salud│ │Subs │ │Ropa │ │ Más │      │
│   └─────┘ └─────┘ └─────┘ └─────┘      │
│                                         │
│   ┌─────────────────────────────────┐   │
│   │  📝 Agregar nota (opcional)     │   │ ◄── Optional Note
│   └─────────────────────────────────┘   │
│                                         │
│   ┌─────────────────────────────────┐   │
│   │                                 │   │
│   │         GUARDAR                 │   │ ◄── Primary CTA
│   │                                 │   │
│   └─────────────────────────────────┘   │
│                                         │
│   ┌─────────────────────────────────┐   │
│   │  🔁 Hacer recurrente            │   │ ◄── Secondary Option
│   └─────────────────────────────────┘   │
│                                         │
└─────────────────────────────────────────┘
```

### 4. Goals Screen (Metas)

```
┌─────────────────────────────────────────┐
│ ←  Mis Metas                    ➕      │ ◄── App Bar
├─────────────────────────────────────────┤
│                                         │
│  Total ahorrado                         │
│  ┌─────────────────────────────────┐    │
│  │                                 │    │
│  │         $ 32,500               │    │ ◄── Total Savings
│  │     en 3 metas activas          │    │
│  │                                 │    │
│  └─────────────────────────────────┘    │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │  🏖️  Vacaciones Europa          │    │
│  │                                 │    │
│  │  ████████████░░░  75%           │    │
│  │                                 │    │
│  │  $7,500 de $10,000              │    │
│  │  Faltan $2,500                  │    │ ◄── Goal Card
│  │                                 │    │
│  │  📅 Meta: 15 Jul 2024           │    │
│  │  ⏱️ Faltan 45 días              │    │
│  │                                 │    │
│  │  ┌───────────┐ ┌───────────┐    │    │
│  │  │+ Depositar│ │- Retirar  │    │    │ ◄── Quick Actions
│  │  └───────────┘ └───────────┘    │    │
│  └─────────────────────────────────┘    │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │  🚗  Auto nuevo                 │    │
│  │                                 │    │
│  │  ████░░░░░░░░░░░  25%           │    │
│  │                                 │    │
│  │  $25,000 de $100,000            │    │
│  │  Faltan $75,000                 │    │
│  │                                 │    │
│  │  📅 Meta: Dic 2025              │    │
│  │  ⏱️ Faltan 18 meses             │    │
│  │                                 │    │
│  │  ┌───────────┐ ┌───────────┐    │    │
│  │  │+ Depositar│ │- Retirar  │    │    │
│  │  └───────────┘ └───────────┘    │    │
│  └─────────────────────────────────┘    │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │  🎓  Fondo emergencia           │    │
│  │                                 │    │
│  │  ██████████████████  100% ✅    │    │ ◄── Completed Goal
│  │                                 │    │
│  │  $15,000 de $15,000 ¡Completa!  │    │
│  └─────────────────────────────────┘    │
│                                         │
├─────────────────────────────────────────┤
│  🏠      💸       ➕       🎯      ⚙️   │
│ Home   Flujo    Nuevo   Metas   Config │
└─────────────────────────────────────────┘
```

### 5. Settings Screen (Configuración)

```
┌─────────────────────────────────────────┐
│ ←  Configuración                        │ ◄── App Bar
├─────────────────────────────────────────┤
│                                         │
│  FINANZAS                               │
│  ┌─────────────────────────────────┐    │
│  │  📊  Presupuestos            →  │    │
│  │       3 presupuestos activos    │    │
│  ├─────────────────────────────────┤    │
│  │  🏷️  Categorías              →  │    │
│  │       12 categorías             │    │
│  ├─────────────────────────────────┤    │
│  │  🔁  Recurrentes             →  │    │
│  │       8 pagos programados       │    │
│  └─────────────────────────────────┘    │
│                                         │
│  PREFERENCIAS                           │
│  ┌─────────────────────────────────┐    │
│  │  💵  Moneda                     │    │
│  │       MXN - Peso mexicano    →  │    │
│  ├─────────────────────────────────┤    │
│  │  🌙  Tema oscuro                │    │
│  │                          [ON]   │    │ ◄── Toggle
│  ├─────────────────────────────────┤    │
│  │  🔔  Notificaciones             │    │
│  │                          [ON]   │    │
│  └─────────────────────────────────┘    │
│                                         │
│  DATOS                                  │
│  ┌─────────────────────────────────┐    │
│  │  📤  Exportar datos          →  │    │
│  │       CSV, PDF                  │    │
│  ├─────────────────────────────────┤    │
│  │  📥  Importar datos          →  │    │
│  ├─────────────────────────────────┤    │
│  │  🗑️  Borrar todo             →  │    │
│  │       Eliminar todos los datos  │    │
│  └─────────────────────────────────┘    │
│                                         │
│  CUENTA                                 │
│  ┌─────────────────────────────────┐    │
│  │  👤  Mi perfil               →  │    │
│  ├─────────────────────────────────┤    │
│  │  🚪  Cerrar sesión              │    │
│  └─────────────────────────────────┘    │
│                                         │
│  ─────────────────────────────────────  │
│                                         │
│  Control Financiero v1.0.0              │
│  Hecho con ❤️                           │
│                                         │
├─────────────────────────────────────────┤
│  🏠      💸       ➕       🎯      ⚙️   │
│ Home   Flujo    Nuevo   Metas   Config │
└─────────────────────────────────────────┘
```

### 6. Budgets Screen (desde Settings)

```
┌─────────────────────────────────────────┐
│ ←  Presupuestos                 ➕      │ ◄── App Bar
├─────────────────────────────────────────┤
│                                         │
│  Mayo 2024                              │
│  ┌─────────────────────────────────┐    │
│  │  Total presupuestado            │    │
│  │  $9,200 / mes                   │    │
│  │                                 │    │
│  │  Gastado: $6,150 (67%)          │    │ ◄── Summary
│  │  Disponible: $3,050             │    │
│  └─────────────────────────────────┘    │
│                                         │
│  ⚠️ CERCA DEL LÍMITE                    │
│  ┌─────────────────────────────────┐    │
│  │  🍔  Comida                     │    │
│  │                                 │    │
│  │  ████████████████░  92%  ⚠️     │    │
│  │                                 │    │ ◄── Warning Card
│  │  $920 de $1,000                 │    │
│  │  Te quedan $80                  │    │
│  │                        Editar → │    │
│  └─────────────────────────────────┘    │
│                                         │
│  EN BUEN ESTADO                         │
│  ┌─────────────────────────────────┐    │
│  │  🚗  Transporte                 │    │
│  │                                 │    │
│  │  ██████████░░░░░░░  58%         │    │
│  │                                 │    │
│  │  $290 de $500                   │    │
│  │  Te quedan $210                 │    │
│  │                        Editar → │    │
│  └─────────────────────────────────┘    │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │  🎮  Entretenimiento            │    │
│  │                                 │    │
│  │  ██████░░░░░░░░░░░  33%         │    │
│  │                                 │    │
│  │  $100 de $300                   │    │
│  │  Te quedan $200                 │    │
│  │                        Editar → │    │
│  └─────────────────────────────────┘    │
│                                         │
│  SIN GASTOS AÚN                         │
│  ┌─────────────────────────────────┐    │
│  │  👕  Ropa                       │    │
│  │  ░░░░░░░░░░░░░░░░░  0%          │    │
│  │  $0 de $400                     │    │
│  └─────────────────────────────────┘    │
│                                         │
├─────────────────────────────────────────┤
│  🏠      💸       ➕       🎯      ⚙️   │
│ Home   Flujo    Nuevo   Metas   Config │
└─────────────────────────────────────────┘
```

### 7. Projection Screen (Modal)

```
┌─────────────────────────────────────────┐
│ ✕  Proyección Financiera               │ ◄── Modal Header
├─────────────────────────────────────────┤
│                                         │
│  ┌───────┐ ┌───────┐ ┌───────┐         │
│  │  3m   │ │  6m   │ │  12m  │         │ ◄── Range Selector
│  │(activo)│ │       │ │       │         │
│  └───────┘ └───────┘ └───────┘         │
│                                         │
│  Resumen próximos 3 meses               │
│  ┌─────────────────────────────────┐    │
│  │  Balance proyectado: +$2,400    │    │
│  │  ✅ Todos los meses positivos   │    │ ◄── Summary
│  └─────────────────────────────────┘    │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │  JUNIO 2024                 ▼   │    │ ◄── Expandable
│  │  ─────────────────────────────  │    │
│  │                                 │    │
│  │  Ingresos esperados             │    │
│  │  💼 Salario         +$5,000    │    │
│  │  💻 Freelance       +$1,200    │    │
│  │                     ─────────   │    │
│  │                     +$6,200    │    │
│  │                                 │    │
│  │  Gastos esperados               │    │
│  │  🏠 Renta           -$1,200    │    │
│  │  🚗 Auto seguro     -$450      │    │
│  │  📱 Netflix         -$15       │    │
│  │  📱 Spotify         -$10       │    │
│  │  💡 Servicios       -$200      │    │
│  │                     ─────────   │    │
│  │                     -$1,875    │    │
│  │                                 │    │
│  │  ━━━━━━━━━━━━━━━━━━━━━━━━━━━   │    │
│  │  Balance mes:    +$4,325  ✅   │    │
│  └─────────────────────────────────┘    │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │  JULIO 2024                 ▶   │    │ ◄── Collapsed
│  │  Balance: +$3,800  ✅           │    │
│  └─────────────────────────────────┘    │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │  AGOSTO 2024                ▶   │    │
│  │  Balance: -$200  ⚠️             │    │ ◄── Warning
│  │  ⚠️ Seguro anual del auto      │    │
│  └─────────────────────────────────┘    │
│                                         │
└─────────────────────────────────────────┘
```

### 8. Categories Manager (desde Settings)

```
┌─────────────────────────────────────────┐
│ ←  Categorías                   ➕      │ ◄── App Bar
├─────────────────────────────────────────┤
│                                         │
│  Buscar categoría...            🔍      │ ◄── Search
│                                         │
│  GASTOS                                 │
│  ┌─────────────────────────────────┐    │
│  │  🟢  Comida                     │    │
│  │       12 transacciones      →   │    │
│  ├─────────────────────────────────┤    │
│  │  🔵  Transporte                 │    │
│  │       8 transacciones       →   │    │
│  ├─────────────────────────────────┤    │
│  │  🟣  Entretenimiento            │    │
│  │       5 transacciones       →   │    │
│  ├─────────────────────────────────┤    │
│  │  🟠  Servicios                  │    │
│  │       4 transacciones       →   │    │
│  ├─────────────────────────────────┤    │
│  │  🔴  Salud                      │    │
│  │       2 transacciones       →   │    │
│  ├─────────────────────────────────┤    │
│  │  🟡  Ropa                       │    │
│  │       1 transacción         →   │    │
│  └─────────────────────────────────┘    │
│                                         │
│  INGRESOS                               │
│  ┌─────────────────────────────────┐    │
│  │  🟢  Salario                    │    │
│  │       Por defecto           🔒  │    │ ◄── Locked
│  ├─────────────────────────────────┤    │
│  │  🔵  Freelance                  │    │
│  │       3 transacciones       →   │    │
│  ├─────────────────────────────────┤    │
│  │  🟣  Inversiones                │    │
│  │       1 transacción         →   │    │
│  └─────────────────────────────────┘    │
│                                         │
├─────────────────────────────────────────┤
│  🏠      💸       ➕       🎯      ⚙️   │
│ Home   Flujo    Nuevo   Metas   Config │
└─────────────────────────────────────────┘
```

### 9. Recurring Manager (desde Settings)

```
┌─────────────────────────────────────────┐
│ ←  Pagos Recurrentes            ➕      │ ◄── App Bar
├─────────────────────────────────────────┤
│                                         │
│  Resumen mensual                        │
│  ┌─────────────────────────────────┐    │
│  │  Gastos fijos:     -$2,450/mes  │    │
│  │  Ingresos fijos:   +$6,200/mes  │    │ ◄── Summary
│  │  ─────────────────────────────  │    │
│  │  Balance fijo:     +$3,750/mes  │    │
│  └─────────────────────────────────┘    │
│                                         │
│  GASTOS RECURRENTES                     │
│  ┌─────────────────────────────────┐    │
│  │  🏠  Renta                      │    │
│  │      $1,200 · Mensual           │    │
│  │      Próximo: 1 Jun         →   │    │
│  ├─────────────────────────────────┤    │
│  │  🚗  Seguro auto                │    │
│  │      $450 · Mensual             │    │
│  │      Próximo: 15 Jun        →   │    │
│  ├─────────────────────────────────┤    │
│  │  📱  Netflix                    │    │
│  │      $15.99 · Mensual           │    │
│  │      Próximo: 22 Jun        →   │    │
│  ├─────────────────────────────────┤    │
│  │  📱  Spotify                    │    │
│  │      $10.99 · Mensual           │    │
│  │      Próximo: 5 Jun         →   │    │
│  ├─────────────────────────────────┤    │
│  │  💪  Gym                        │    │
│  │      $50 · Mensual              │    │
│  │      Próximo: 1 Jun         →   │    │
│  └─────────────────────────────────┘    │
│                                         │
│  INGRESOS RECURRENTES                   │
│  ┌─────────────────────────────────┐    │
│  │  💼  Salario                    │    │
│  │      $5,000 · Mensual           │    │
│  │      Próximo: 30 Jun        →   │    │
│  ├─────────────────────────────────┤    │
│  │  💻  Cliente freelance          │    │
│  │      $1,200 · Mensual           │    │
│  │      Próximo: 15 Jun        →   │    │
│  └─────────────────────────────────┘    │
│                                         │
├─────────────────────────────────────────┤
│  🏠      💸       ➕       🎯      ⚙️   │
│ Home   Flujo    Nuevo   Metas   Config │
└─────────────────────────────────────────┘
```

---

## Componentes Reutilizables

### Componentes Core

| Componente | Uso | Props principales |
|------------|-----|-------------------|
| `BalanceCard` | Mostrar balance principal | amount, trend, trendPercent |
| `SummaryCard` | Cards de ingresos/gastos | title, amount, icon, color, trend |
| `ProgressBar` | Presupuestos y metas | current, total, color, showWarning |
| `TransactionItem` | Items en listas | type, title, amount, category, date, isRecurring |
| `GoalCard` | Tarjeta de meta | title, current, target, deadline, color |
| `CategoryChip` | Selector de categoría | icon, label, color, selected |
| `AmountInput` | Input de dinero | value, currency, onChange |
| `PeriodPills` | Selector de período | options, selected, onChange |
| `EmptyState` | Estados vacíos | icon, title, description, action |

### Componentes de Navegación

| Componente | Uso |
|------------|-----|
| `BottomNavBar` | Navegación principal 5 tabs |
| `FloatingActionButton` | Botón central ➕ |
| `AppBarWithActions` | Header con acciones |
| `BottomSheet` | Modal desde abajo |

### Componentes de Feedback

| Componente | Uso |
|------------|-----|
| `Toast` | Notificaciones temporales |
| `ConfirmDialog` | Confirmación de acciones destructivas |
| `LoadingState` | Skeleton loaders |
| `ErrorState` | Manejo de errores |

---

## Estados de la App

### Estados Vacíos

```
┌─────────────────────────────────────────┐
│                                         │
│              📊                         │
│                                         │
│     Sin movimientos aún                 │
│                                         │
│   Registra tu primer gasto o ingreso    │
│   para comenzar a ver tu flujo          │
│                                         │
│      [ ➕ Registrar movimiento ]        │
│                                         │
└─────────────────────────────────────────┘
```

### Estados de Carga

```
┌─────────────────────────────────────────┐
│                                         │
│  ┌─────────────────────────────────┐    │
│  │  ░░░░░░░░░░░░░░░░░░░░░░░░░░░░  │    │
│  │  ░░░░░░░░░░░░░░░░░░░░░░░░░░░░  │    │ ◄── Skeleton
│  │  ░░░░░░░░░░░░░░░░░░░░░░░░░░░░  │    │
│  └─────────────────────────────────┘    │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │  ░░░░░░░░░░░░░░░░░░░░░░░░░░░░  │    │
│  │  ░░░░░░░░░░░░░░░░░░░░░░░░░░░░  │    │
│  └─────────────────────────────────┘    │
│                                         │
└─────────────────────────────────────────┘
```

### Estados de Error

```
┌─────────────────────────────────────────┐
│                                         │
│              ⚠️                         │
│                                         │
│     No pudimos cargar tus datos         │
│                                         │
│   Revisa tu conexión a internet         │
│   e intenta de nuevo                    │
│                                         │
│         [ Reintentar ]                  │
│                                         │
└─────────────────────────────────────────┘
```

---

## Interacciones y Gestos

| Gesto | Acción | Pantalla |
|-------|--------|----------|
| **Pull to refresh** | Recargar datos | Home, Flujo, Metas |
| **Swipe left** | Eliminar item | Transacciones, Metas |
| **Swipe right** | Acción rápida (editar) | Transacciones |
| **Long press** | Menú contextual | Cualquier item |
| **Tap + hold** | Reordenar | Categorías |
| **Pinch** | Zoom en gráficos | Home (gráficos) |

---

## Próximos Pasos

1. **Validar wireframes** con usuarios reales
2. **Crear design tokens** (colores, tipografía, espaciado)
3. **Diseñar componentes** en Figma/Sketch
4. **Definir animaciones** y transiciones
5. **Crear prototipos** interactivos
6. **Implementar** siguiendo la arquitectura propuesta

---

*Documento creado como guía de producto para la app móvil de Control Financiero Personal*
