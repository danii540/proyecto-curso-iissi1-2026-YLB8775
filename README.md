# ACADEMIA DE FÚTBOL "Gol & Formación"
 
## Miembros del grupo L6-DF-8 

1. Urbano Castro, Ignacio
2. Lorenzo Raposo, Daniel
3. Romero Gómez, Rafael
4. Camargo Moral, Julian

## 1. Introducción al problema

La Academia de Fútbol "Gol & Formación" ha experimentado un crecimiento en su volumen de alumnos durante los últimos años. Lo que comenzó como una pequeña escuela y equipo local ha evolucionado hasta convertirse en un reconocido club deportivo. En la actualidad, la institución centra su actividad exclusivamente en la vertiente formativa y deportiva.

Gestión Deportiva y Académica: Coordinación de equipos federados y de escuela en distintas categorías de edad (desde Prebenjamín hasta Juvenil), supervisión del cuerpo técnico, planificación de   sesiones de entrenamiento en pistas específicas y control de cuotas mensuales de los alumnos. 



## 2. Glosario de términos

Los términos específicos empleados en el dominio del problema son los siguientes:

* **Campo:** Instalación deportiva que el Gestor alquila para la realización de entrenamientos. El modelo conceptual solo recoge sus atributos ubicación y estado, su estado puede ser activo o inactivo.

* **Equipo:** Grupo deportivo identificado por `grupo` y `temporada`. Un equipo puede tener hasta 25 jugadores.
  
* **Gestor:** Perfil derivado de Usuario.

* **Jugador:** Perfil derivado de Usuario, con el atributo propio de 'fechaNacimiento' y atributos derivados de usurio. Realiza pagos, juega en equipos, asiste a sesiones de entrenamiento.

* **Pago:** Registro asociado a un Jugador que recoge `importe` y `fecha`. El pago mensual debe estar realizado para que el jugador participe en el entrenamiento.

* **Participación:** Clase de asociación entre Jugador y SesionEntrenamiento que registra `fechaAcude` y `Rendimiento`. El rendimiento debe estar entre 0 y 10.

* **SesionEntrenamiento:** Sesión con `fechaHoraInicio` y `fechaHoraFin`, relacionada con un equipo ,con las participaciones de los jugadores y se realiza en un campo.

* **Usuario:** Clase base con los atributos `email` ,`contraseña` , `nombre` y `telefono`. La especialización en Jugador y Gestor es completa y disjunta: todo Usuario pertenece a uno de esos dos tipos.

## 3. Visión general del sistema

### 3.1. Requisitos generales

El sistema de gestión de la academia de fútbol administra usuarios, equipos, entrenamientos, pagos y campos deportivos. El modelo conceptual establece las siguientes relaciones y restricciones:

* **RG-01. Gestión de usuarios:** registrar a gestores y jugadores con sus credenciales de acceso.
* **RG-02. Gestión de equipos:** organizar a los jugadores en equipos por grupo y temporada, respetando el cupo máximo.
* **RG-03. Gestión de campos y sesiones:** registrar los campos alquilados y programar sesiones de entrenamiento en ellos.
* **RG-04. Control de cuotas:** registrar los pagos y detectar a los jugadores que no han pagado el mes.
* **RG-05. Seguimiento deportivo:** registrar la asistencia y el rendimiento de cada jugador en cada sesión y consultarlos.

### 3.2. Usuarios del sistema

| **Tipo de actor** | **Rol / perfil** | **Descripción** |
| :--- | :--- | :--- |
| **Gestor** | Personal administrativo | Alquila campos, organiza equipos, programa sesiones y registra pagos y asistencias. Consulta todos los listados. |
| **Jugador** | Alumno de la academia | Paga la cuota mensual, juega en equipos y asiste a las sesiones. |

Ambos tienen las credenciales y datos de contacto de Usuario (`email`, `contraseña`, `nombre`, `telefono`). Todo usuario es exactamente de uno de los dos tipos.

## 4. Catálogo de requisitos

### 4.1. Requisitos funcionales

### R.F.01. Registrar los pagos de un jugador

**Como** Gestor

**Quiero** registrar el importe y la fecha de los pagos de cada jugador

**Para** controlar el abono mensual de la academia.

**Prueba de aceptación**

* Registrar para cada Pago el `importe` y la `fecha`.
* Asociar cada pago con el Jugador correspondiente.
* Comprobar que el jugador ha realizado el pago mensual antes de permitirle participar en el entrenamiento.
* Se registra un pago de 45 € a un jugador y su total pagado aumenta en 45 €.

---

### R.F.02. Gestionar los equipos y sus jugadores

**Como** Gestor

**Quiero** gestionar los equipos por grupo y temporada

**Para** organizar a los jugadores de la academia.

**Prueba de aceptación**

* Registrar el `grupo` y la `temporada` de cada Equipo.
* Asociar los jugadores con sus equipos.
* Comprobar que un equipo no supere el máximo de 25 jugadores.

---

### R.F.03. Registrar sesiones y participaciones

**Como** Gestor

**Quiero** registrar las sesiones de entrenamiento y la participación de cada jugador

**Para** llevar el control de la asistencia y del rendimiento deportivo.

**Prueba de aceptación**

* Registrar para cada sesión la `fechaHoraInicio` y la `fechaHoraFin`.
* Asociar las sesiones con los equipos correspondientes.
* Registrar la participación de cada Jugador en cada sesión mediante la clase de asociación Participación.
* Guardar en cada Participación la `fechaAcude` y el `Rendimiento`.
* Validar que el `Rendimiento` esté entre 0 y 10.
* Comprobar que el jugador haya realizado el pago mensual antes de participar.

---

### R.F.04. Alquilar campos deportivos

**Como** Gestor

**Quiero** alquilar campos deportivos

**Para** disponer de instalaciones para la actividad de la academia.

**Prueba de aceptación**

* Asociar los campos alquilados con el Gestor.
* Registrar y consultar los tres atributos del Campo (`Item 1`, `Item 2` e `Item 3`), cuyos nombres aparecen así en el modelo conceptual.

---

## 4.1.1. Requisitos de información

#### R.I.01. Datos de usuario

**Como** Gestor

**Quiero** disponer de la información sobre los usuarios

**Para** que puedan identificarse en el sistema.

**Prueba de aceptación**

*  Se registra un usuario con todos sus datos y aparece en los listados.
* Se intenta registrar un usuario con un email ya registrado y se recibe un error.
* No se permiten usuarios sin alguno de sus datos.
* Todo usuario registrado es jugador o gestor, nunca los dos.

---

#### R.I.02. Datos del jugador

**Como** Gestor

**Quiero** guardar los datos de los jugadores

**Para** gestionar su participación en la academia.

**Prueba de aceptación**

* Guardar el `nombre`, la `fechaNacimiento` y el `telefono`.
* Incluir las credenciales heredadas de Usuario.
* No se permite registrar un jugador sin`fechaNacimiento`.

---

#### R.I.03. Datos del gestor

**Como** Gestor

**Quiero** guardar mis datos de perfil y saber qué campos se alquilan

**Para** realizar las gestiones de la academia.

**Prueba de aceptación**

* Se registra un campo alquilado por un gestor y aparece ese gestor como responsable en el calendario (RF-04).

---

#### R.I.04. Datos del equipo

**Como** Gestor

**Quiero** disponer del grupo y la temporada de cada equipo y de sus jugadores

**Para** organizar la academia por temporadas.

**Prueba de aceptación**

* Guardar el `grupo` y la `temporada`.
* Asociar el Equipo con sus jugadores.
* Respetar el máximo de 25 jugadores por equipo.

---


#### R.I.05. Datos de la sesión de entrenamiento

**Como** Gestor

**Quiero** disponer de la fecha y hora de inicio y de fin de cada sesión, del equipo que entrena y del campo donde se realiza

**Para** planificar los entrenamientos de los equipos.

**Prueba de aceptación**

* Guardar `fechaHoraInicio` y `fechaHoraFin`.
* Asociar las sesiones con los equipos.
* Registrar las participaciones de los jugadores en cada sesión.
* Al eliminar un equipo se eliminan también sus sesiones.

---

#### R.I.06. Datos de participación y rendimiento

**Como** Gestor

**Quiero** guardar la asistencia y el rendimiento de cada jugador en las sesiones

**Para** consultar su actividad deportiva.

**Prueba de aceptación**

* Guardar `fechaAcude` y `Rendimiento` en la clase de asociación Participación.
* Asociar cada Participación con un Jugador y una SesionEntrenamiento.
* Validar que `Rendimiento` esté entre 0 y 10.

---

#### R.I.07. Datos del pago

**Como** Gestor

**Quiero** disponer del importe y la fecha de cada pago y del jugador que lo realiza

**Para** controlar las cuotas.

**Prueba de aceptación**

* Guardar `importe` y `fecha`.
* Asociar cada Pago con el Jugador correspondiente.
* Comprobar que el pago mensual esté realizado antes de la participación del jugador en el entrenamiento.

---

#### R.I.08. Datos del campo

**Como** Gestor

**Quiero**  disponer de la ubicación y el estado (activo o inactivo) de cada campo y del gestor que lo alquila

**Para** gestionar las instalaciones.

**Prueba de aceptación**

* Asociar cada Campo con el Gestor que lo alquila.
* Se intenta registrar un campo con un estado distinto de activo o inactivo y se recibe un error.

---

### 4.1.2. Reglas de negocio

#### R.N.01. Pago mensual para participar

El pago mensual debe estar realizado para que un Jugador participe en el entrenamiento.

#### R.N.02. Rango del rendimiento

El valor de `Rendimiento` registrado en una Participación debe estar entre 0 y 10.

#### R.N.03. Pago corriente

No se puede introducir una sesión de entrenamiento si el jugador no tiene el pago corriente de ese mes

#### R.N.04. Participación en Sesion de Entrenamiento

Un jugador no puede participar en una sesión de entrenamiento a la que no pertenece

---

## 4.2. Mapa de historias de usuario

| ID Historia | Rol / Actor | Servicio / Acción | Requisito relacionado | Regla de negocio |
| :--- | :--- | :--- | :--- | :--- |
| **HU-01** | Gestor | Registrar y consultar los pagos de los jugadores | R.F.01, R.I.07 | R.N.01 |
| **HU-02** | Gestor | Organizar equipos y asignarles jugadores por grupo y temporada (máximo 25 por equipo) | R.F.02, R.I.04 | - |
| **HU-03** | Gestor | Registrar sesiones de entrenamiento asociadas a un equipo y a un campo | R.F.03, R.I.05 | R.N.04 |
| **HU-04** | Gestor | Registrar la asistencia y el rendimiento de cada jugador en las sesiones | R.F.03, R.I.06 | R.N.01, R.N.02, R.N.04 |
| **HU-05** | Gestor | Alquilar y gestionar los campos deportivos | R.F.04, R.I.8 | - |
| **HU-06** | Gestor | Gestionar los datos de los usuarios (jugadores y gestor) y sus credenciales | R.I.01, R.I.02, R.I.03 | - |

## 4.3. Requisitos no funcionales (opcional)

### R.N.F. 01. Guardar contraseñas de forma segura
Como Jugador / Gestor quiero que mi clave se guarde encriptada en la base de datos para que nadie pueda robármela.

### R.N.F. 02. Control automático de fallos en los datos
Como Gestor quiero que el sistema me avise o me bloquee si pongo mal una nota o un contrato para no guardar datos incorrectos por descuido.


-- fin entregable 1 --

## 5. Modelo conceptual

### 5.1. Diagrama de clases UML

```mermaid
classDiagram
direction TB

class Usuario {
  +String email
  +String contraseña
  +String nombre
  +String telefono
}
class Jugador {
  +Date fechaNacimiento
}
class Gestor
class Equipo {
  +String grupo
  +String temporada
}
class Pago {
  +Decimal importe
  +Date fecha
}
class SesionEntrenamiento {
  +DateTime fechaHoraInicio
  +DateTime fechaHoraFin
}
class Participacion {
  +Date fechaAcude
  +Integer Rendimiento
}
class Campo {
  +String ubicacion
  +Estado estado
}
class Estado {
  <<enumeration>>
  activo
  inactivo
}

Usuario <|-- Jugador
Usuario <|-- Gestor
Jugador "0..25" -- "*" Equipo : juega en
Jugador "1" -- "*" Pago : realiza
Equipo "1" *-- "*" SesionEntrenamiento : hace
Jugador "*" -- "*" SesionEntrenamiento : entrena
Participacion .. Jugador : clase de asociación
Participacion .. SesionEntrenamiento : clase de asociación
Gestor "1" -- "*" Campo : alquila
SesionEntrenamiento "*" -- "1" Campo : se ubica en
Campo ..> Estado

note for Usuario "{completa, disjunta}: todo Usuario es Jugador o Gestor"
note for Equipo "Máx. 25 jugadores por equipo"
note for Pago "R01: el pago mensual debe estar realizado para participar en el entrenamiento"
note for Participacion "R02: el Rendimiento debe estar entre 0 y 10"
note for SesionEntrenamiento "R03: no se puede introducir una sesión si un jugador no tiene el pago corriente de ese mes"
note for Jugador "R04: un jugador no puede participar en una sesión de un equipo al que no pertenece"
```

> `Participacion` es la clase de asociación entre `Jugador` y `SesionEntrenamiento` (Mermaid no soporta clases de asociación de forma nativa, por eso se representa con dos líneas discontinuas).

#### Restricciones del modelo

| ID | Contexto | Restricción (lenguaje natural) | Restricción (OCL) | Requisito |
|----|----------|--------------------------------|-------------------|-----------|
| R01 | `Participacion` | El jugador tiene algún pago en el mes de la sesión. | `context Participacion inv R01: self.jugador.pago->exists(p \| p.fecha.month() = self.sesionEntrenamiento.fechaHoraInicio.month() and p.fecha.year() = self.sesionEntrenamiento.fechaHoraInicio.year())` | RN-01 |
| R02 | `Participacion` | El rendimiento está entre 0 y 10. | `context Participacion inv R02: self.rendimiento >= 0 and self.rendimiento <= 10` | RN-02 |
| R03 | `Participacion` | El jugador pertenece al equipo de la sesión. | `context Participacion inv R03: self.sesionEntrenamiento.equipo.jugador->includes(self.jugador)` | RN-03 |
| R04 | `Equipo` | Un equipo no tiene más de 25 jugadores (también expresado en la multiplicidad `0..25`). | `context Equipo inv R04: self.jugador->size() <= 25` | RN-04 |
| R05 | `SesionEntrenamiento` | La sesión se realiza en un campo activo. | `context SesionEntrenamiento inv R05: self.campo.estado = Estado::activo` | RN-05 |
| R06 | `Equipo` | No hay dos equipos con el mismo grupo y temporada. | `context Equipo inv R06: Equipo.allInstances()->isUnique(e \| Tuple{g = e.grupo, t = e.temporada})` | RI-04 |
| R07 | `Usuario` | Todo usuario es Jugador o Gestor, y solo uno de los dos. | `{completa, disjunta}` | RI-01 |
| R08 | `SesionEntrenamiento` | La sesión termina después de empezar. | `context SesionEntrenamiento inv R08: self.fechaHoraFin > self.fechaHoraInicio` | RI-05 |
| R09 | `Participacion` | La fecha de asistencia es el día de la sesión. | `context Participacion inv R09: self.fechaAcude = self.sesionEntrenamiento.fechaHoraInicio.date()` | RI-06 |

---

### 5.2. Escenarios de prueba

Cada escenario se representa con un diagrama de objetos y se ejecuta en SQL con el procedimiento `PR_EJECUTAR_ESCENARIOS` del script `5.script_poblado_tablas.sql`, que usa los mismos datos.

**Datos comunes a todos los escenarios**

* La gestora **Marta Gómez** alquila el **Polideportivo Norte** (activo) y el **Campo Municipal Sur** (inactivo).
* **Lucas Martín** y **Ana Ruiz** juegan en **Alevín A** (temporada 2026/2027). **Pablo Díaz** juega en **Cadete B** (2026/2027).
* Pagos: Lucas, 45 € el 02/11/2026; Ana, 45 € el 03/10/2026; Pablo, 50 € el 05/11/2026.
* Alevín A tiene dos sesiones en el Polideportivo Norte: el 10/11/2026 y el 17/11/2026, ambas de 17:00 a 18:30.

---

#### Escenario 1: Participación válida (caso correcto)

* **Acción:** registrar que Lucas acude a la sesión del 10/11/2026 con un `Rendimiento` de 8.
* **Resultado esperado:** se acepta. Lucas tiene pagado noviembre (R01), el rendimiento está entre 0 y 10 (R02), Lucas juega en Alevín A (R03), el campo está activo (R05) y acude el mismo día de la sesión (R09).

```mermaid
classDiagram
direction LR
class g1["g1 : Gestor"] {
  nombre = Marta Gómez
  telefono = 600111222
}
class c1["c1 : Campo"] {
  ubicacion = Polideportivo Norte
  estado = activo
}
class eq1["eq1 : Equipo"] {
  grupo = Alevín A
  temporada = 2026/2027
}
class j1["j1 : Jugador"] {
  nombre = Lucas Martín
  fechaNacimiento = 2015-05-12
}
class pg1["pg1 : Pago"] {
  importe = 45.00
  fecha = 2026-11-02
}
class s1["s1 : SesionEntrenamiento"] {
  fechaHoraInicio = 2026-11-10 17:00
  fechaHoraFin = 2026-11-10 18:30
}
class p1["p1 : Participacion"] {
  fechaAcude = 2026-11-10
  Rendimiento = 8
}
g1 -- c1 : alquila
j1 -- eq1 : juega en
j1 -- pg1 : realiza
eq1 *-- s1 : hace
s1 -- c1 : se ubica en
j1 -- s1 : entrena
p1 .. j1
p1 .. s1
```

---

#### Escenario 2: Jugadora sin el pago del mes (viola R01)

* **Acción:** registrar que Ana acude a la sesión del 10/11/2026 con un `Rendimiento` de 7.
* **Resultado esperado:** se rechaza. El último pago de Ana es de octubre y la sesión es de noviembre (R.N.01 y R.N.03).

```mermaid
classDiagram
direction LR
class eq1["eq1 : Equipo"] {
  grupo = Alevín A
  temporada = 2026/2027
}
class j2["j2 : Jugador"] {
  nombre = Ana Ruiz
  fechaNacimiento = 2015-08-20
}
class pg2["pg2 : Pago"] {
  importe = 45.00
  fecha = 2026-10-03
}
class s1["s1 : SesionEntrenamiento"] {
  fechaHoraInicio = 2026-11-10 17:00
  fechaHoraFin = 2026-11-10 18:30
}
class p2["p2 : Participacion"] {
  fechaAcude = 2026-11-10
  Rendimiento = 7
}
j2 -- eq1 : juega en
j2 -- pg2 : realiza
eq1 *-- s1 : hace
p2 .. j2
p2 .. s1
note for p2 "INVÁLIDA: no hay pago de noviembre (R01)"
```

---

#### Escenario 3: Rendimiento fuera de rango (viola R02)

* **Acción:** registrar que Lucas acude a la sesión del 17/11/2026 con un `Rendimiento` de 11.
* **Resultado esperado:** se rechaza (R.N.02). Con un valor de 0, 5 o 10 se aceptaría.

```mermaid
classDiagram
direction LR
class j1["j1 : Jugador"] {
  nombre = Lucas Martín
}
class s2["s2 : SesionEntrenamiento"] {
  fechaHoraInicio = 2026-11-17 17:00
  fechaHoraFin = 2026-11-17 18:30
}
class p3["p3 : Participacion"] {
  fechaAcude = 2026-11-17
  Rendimiento = 11
}
p3 .. j1
p3 .. s2
note for p3 "INVÁLIDA: Rendimiento fuera de 0..10 (R02)"
```

---

#### Escenario 4: Jugador de otro equipo (viola R03)

* **Acción:** registrar que Pablo (Cadete B) acude a la sesión de Alevín A del 10/11/2026 con un `Rendimiento` de 9.
* **Resultado esperado:** se rechaza (R.N.04), aunque Pablo tiene pagado noviembre.

```mermaid
classDiagram
direction LR
class eq1["eq1 : Equipo"] {
  grupo = Alevín A
  temporada = 2026/2027
}
class eq2["eq2 : Equipo"] {
  grupo = Cadete B
  temporada = 2026/2027
}
class j3["j3 : Jugador"] {
  nombre = Pablo Díaz
  fechaNacimiento = 2011-02-10
}
class pg3["pg3 : Pago"] {
  importe = 50.00
  fecha = 2026-11-05
}
class s1["s1 : SesionEntrenamiento"] {
  fechaHoraInicio = 2026-11-10 17:00
  fechaHoraFin = 2026-11-10 18:30
}
class p4["p4 : Participacion"] {
  fechaAcude = 2026-11-10
  Rendimiento = 9
}
j3 -- eq2 : juega en
j3 -- pg3 : realiza
eq1 *-- s1 : hace
p4 .. j3
p4 .. s1
note for p4 "INVÁLIDA: j3 no juega en eq1 (R03)"
```

---

#### Escenario 5: Equipo completo (viola R04)

* **Precondición:** el equipo Infantil A (2026/2027) ya tiene 25 jugadores.
* **Acción:** añadir a Infantil A un jugador número 26.
* **Resultado esperado:** se rechaza (R.I.04 y R.F.02).

```mermaid
classDiagram
direction LR
class eq3["eq3 : Equipo"] {
  grupo = Infantil A
  temporada = 2026/2027
}
class j1_25["j1..j25 : Jugador"] {
  25 instancias
}
class j26["j26 : Jugador"] {
  nombre = Jugador Infantil 26
}
j1_25 -- eq3 : juega en
j26 -- eq3 : juega en
note for j26 "INVÁLIDO: sería el jugador 26 (R04)"
```

---

#### Escenario 6: Sesión en un campo inactivo (viola R05)

* **Acción:** programar una sesión de Alevín A el 24/11/2026, de 17:00 a 18:30, en el Campo Municipal Sur.
* **Resultado esperado:** se rechaza, porque el campo está inactivo (R.I.08).

```mermaid
classDiagram
direction LR
class g1["g1 : Gestor"] {
  nombre = Marta Gómez
}
class c2["c2 : Campo"] {
  ubicacion = Campo Municipal Sur
  estado = inactivo
}
class eq1["eq1 : Equipo"] {
  grupo = Alevín A
  temporada = 2026/2027
}
class s3["s3 : SesionEntrenamiento"] {
  fechaHoraInicio = 2026-11-24 17:00
  fechaHoraFin = 2026-11-24 18:30
}
g1 -- c2 : alquila
eq1 *-- s3 : hace
s3 -- c2 : se ubica en
note for s3 "INVÁLIDA: el campo está inactivo (R05)"
```

---

#### Escenarios adicionales

Estos escenarios no llevan diagrama de objetos; se comprueban en el mismo procedimiento `PR_EJECUTAR_ESCENARIOS`.

| Escenario | Restricción | Acción | Resultado esperado |
| :--- | :--- | :--- | :--- |
| 7 | R06 | Crear otro equipo "Alevín A" en la temporada 2026/2027 | Rechazado |
| 8 | R07 | Cambiar a Lucas de tipo JUGADOR a GESTOR | Rechazado |
| 9 | R08 | Programar una sesión de 19:00 a 18:00 | Rechazado |
| 10 | R09 | Registrar a Lucas en la sesión del 17/11 con `fechaAcude` 18/11 | Rechazado |
| 11 | R04 | Mover a Pablo a Infantil A, que ya tiene 25 jugadores | Rechazado |
| 12 | R01, R03 | Cambiar de equipo la sesión del 10/11, que ya tiene participaciones | Rechazado |

---

## 6. Matrices de trazabilidad

Las matrices relacionan los requisitos de información y las reglas de negocio (filas) con los elementos del modelo conceptual (columnas). Por legibilidad se dividen en tres tablas con las mismas filas.

### 6.1. Requisitos vs. entidades

| | Usuario | Jugador | Gestor | Equipo | Pago | SesionEntrenamiento | Participacion | Campo | Estado |
| :--- | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: |
| **R.I.01** | X | X | X | | | | | | |
| **R.I.02** | X | X | | | | | | | |
| **R.I.03** | | | X | | | | | X | |
| **R.I.04** | | X | | X | | | | | |
| **R.I.05** | | | | X | | X | X | X | |
| **R.I.06** | | X | | | | X | X | | |
| **R.I.07** | | X | | | X | | | | |
| **R.I.08** | | | X | | | | | X | X |
| **R.N.01** | | X | | | X | | X | | |
| **R.N.02** | | | | | | | X | | |
| **R.N.03** | | X | | | X | X | X | | |
| **R.N.04** | | X | | X | | X | X | | |

### 6.2. Requisitos vs. asociaciones

| | Generalización Usuario | juega en (Jugador–Equipo) | realiza (Jugador–Pago) | hace (Equipo–SesionEntrenamiento) | entrena (Jugador–SesionEntrenamiento) | alquila (Gestor–Campo) | se ubica en (SesionEntrenamiento–Campo) |
| :--- | :-: | :-: | :-: | :-: | :-: | :-: | :-: |
| **R.I.01** | X | | | | | | |
| **R.I.02** | X | | | | | | |
| **R.I.03** | X | | | | | X | |
| **R.I.04** | | X | | | | | |
| **R.I.05** | | | | X | X | | X |
| **R.I.06** | | | | | X | | |
| **R.I.07** | | | X | | | | |
| **R.I.08** | | | | | | X | |
| **R.N.01** | | | X | | X | | |
| **R.N.02** | | | | | X | | |
| **R.N.03** | | | X | X | X | | |
| **R.N.04** | | X | | X | X | | |

### 6.3. Requisitos vs. restricciones

| | R01 | R02 | R03 | R04 | R05 | R06 | R07 | R08 | R09 |
| :--- | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: |
| **R.I.01** | | | | | | | X | | |
| **R.I.02** | | | | | | | | | |
| **R.I.03** | | | | | | | | | |
| **R.I.04** | | | | X | | X | | | |
| **R.I.05** | | | | | | | | X | |
| **R.I.06** | | X | | | | | | | X |
| **R.I.07** | X | | | | | | | | |
| **R.I.08** | | | | | X | | | | |
| **R.N.01** | X | | | | | | | | |
| **R.N.02** | | X | | | | | | | |
| **R.N.03** | X | | | | | | | | |
| **R.N.04** | | | X | | | | | | |

-- fin entregable 2 --

## 7. Modelo relacional en 3FN

### 7.1. Relaciones obtenidas al aplicar la transformación del modelo conceptual

Notación: `PK` clave primaria, `AK` clave alternativa, `FK(atributo)/Relación` clave ajena.

**Usuarios**(id_usuario, email, password, nombre, telefono, tipo_usuario)
* PK(id_usuario)
* AK(email)
* tipo_usuario ∈ {JUGADOR, GESTOR}

**Jugadores**(id_usuario, fecha_nacimiento)
* PK(id_usuario)
* FK(id_usuario)/Usuarios

**Gestores**(id_usuario)
* PK(id_usuario)
* FK(id_usuario)/Usuarios

**Campos**(id_campo, ubicacion, estado, id_gestor)
* PK(id_campo)
* FK(id_gestor)/Gestores — asociación *alquila* (1:N)
* estado ∈ {ACTIVO, INACTIVO}

**Equipos**(id_equipo, grupo, temporada)
* PK(id_equipo)
* AK(grupo, temporada) — R06

**Pertenece_Equipo**(id_jugador, id_equipo)
* PK(id_jugador, id_equipo)
* FK(id_jugador)/Jugadores
* FK(id_equipo)/Equipos
* Asociación *juega en* (N:M)

**Pagos**(id_pago, importe, fecha, id_jugador)
* PK(id_pago)
* FK(id_jugador)/Jugadores — asociación *realiza* (1:N)
* importe > 0

**Sesiones_Entrenamiento**(id_sesion, fecha_hora_inicio, fecha_hora_fin, id_equipo, id_campo)
* PK(id_sesion)
* FK(id_equipo)/Equipos — composición *hace* (1:N, borrado en cascada)
* FK(id_campo)/Campos — asociación *se ubica en* (1:N)
* fecha_hora_fin > fecha_hora_inicio — R08

**Participaciones**(id_jugador, id_sesion, fecha_acude, rendimiento)
* PK(id_jugador, id_sesion)
* FK(id_jugador)/Jugadores
* FK(id_sesion)/Sesiones_Entrenamiento
* Clase de asociación *entrena* (N:M)
* 0 ≤ rendimiento ≤ 10 — R02

**Correspondencia de nombres entre el modelo conceptual y el relacional**

| Modelo conceptual | Modelo relacional |
| :--- | :--- |
| `contraseña` | `password` |
| `fechaNacimiento` | `fecha_nacimiento` |
| `fechaHoraInicio`, `fechaHoraFin` | `fecha_hora_inicio`, `fecha_hora_fin` |
| `fechaAcude` | `fecha_acude` |
| `Rendimiento` | `rendimiento` |
| Enumerado `Estado` {activo, inactivo} | `estado` con `CHECK` {ACTIVO, INACTIVO} |

**Decisiones de diseño**

* **Claves de las relaciones N:M.** En `Pertenece_Equipo` y `Participaciones` la pareja de claves ajenas es la clave primaria, en lugar de añadir un identificador artificial con la pareja como AK. Ambas opciones son equivalentes; elegimos la compuesta porque ninguna otra tabla referencia a estas dos.
* **Enumerado `Estado`.** Al tener solo dos valores fijos, se transforma en un atributo con una restricción `CHECK` en lugar de en una tabla aparte.
* **Borrado en cascada.** Al borrar un usuario se borran sus datos de jugador o gestor, sus pagos, sus pertenencias a equipos y sus participaciones. Al borrar un equipo se borran sus sesiones (composición *hace*) y, con ellas, sus participaciones. No se puede borrar un gestor que tenga campos ni un campo que tenga sesiones.
* **3FN.** Todos los atributos son atómicos, no hay dependencias parciales de la clave en las tablas con clave compuesta y ningún atributo no clave depende de otro atributo no clave.

### 7.2. Justificación de la estrategia de transformación de jerarquías

La jerarquía `Usuario` → {`Jugador`, `Gestor`} es **completa y disjunta** (R07, R.I.01). Hemos elegido la estrategia de **una relación para cada clase de la jerarquía** (`Usuarios`, `Jugadores` y `Gestores`) por estos motivos:

1. **Claves ajenas por rol.** Cada subclase tiene asociaciones propias: `Jugador` con pagos, equipos y participaciones, y `Gestor` con campos. Al tener tablas separadas, las claves ajenas apuntan a `Jugadores` o a `Gestores`, y la propia estructura impide, por ejemplo, que un gestor juegue en un equipo o que un jugador alquile un campo.
2. **Sin valores nulos.** `fecha_nacimiento` solo existe en `Jugadores`. Con una única tabla para toda la jerarquía quedaría a `NULL` en todos los gestores.
3. **Atributos comunes en un solo sitio.** `email` es único para todos los usuarios con una sola restricción `UNIQUE`. Con una tabla por cada subclase habría que comprobarlo entre dos tablas.

**Cómo se garantiza R07 en SQL**

* **Disjunta:** el atributo discriminante `tipo_usuario` de `Usuarios` y los triggers `TRG_DISJUNCION_JUGADOR_INS/_UPD` y `TRG_DISJUNCION_GESTOR_INS/_UPD` impiden que un usuario esté en la subclase que no le corresponde. `TRG_TIPO_USUARIO_UPD` impide cambiar el tipo de un usuario ya registrado.
* **Completa:** los procedimientos `PR_REGISTRAR_JUGADOR` y `PR_REGISTRAR_GESTOR` dan de alta la fila de `Usuarios` y la de su subclase en una misma transacción. MariaDB no admite restricciones diferidas, así que un `INSERT` directo en `Usuarios` sin pasar por estos procedimientos dejaría un usuario sin subclase; por eso las altas de usuarios se hacen siempre mediante los procedimientos.
* **Coste de la decisión:** `tipo_usuario` repite la información de estar en `Jugadores` o en `Gestores`, y los triggers anteriores son los que mantienen ambas cosas sincronizadas.

---

## 8. Matriz de trazabilidad MC / SQL

### 8.1. Restricciones del modelo conceptual

| Restricción MC | Descripción | Elemento SQL | Mecanismo |
| :--- | :--- | :--- | :--- |
| **R01** | Pago en el mes de la sesión | `TRG_VALIDAR_PARTICIPACION_INS`, `TRG_VALIDAR_PARTICIPACION_UPD`, `FN_TIENE_PAGO_CORRIENTE`, `TRG_SESION_UPD` | Triggers `BEFORE INSERT` / `BEFORE UPDATE` y función |
| **R02** | `Rendimiento` entre 0 y 10 | `CHK_RENDIMIENTO` | `CHECK` en `Participaciones` |
| **R03** | El jugador pertenece al equipo de la sesión | `TRG_VALIDAR_PARTICIPACION_INS`, `TRG_VALIDAR_PARTICIPACION_UPD`, `TRG_SESION_UPD` | Triggers `BEFORE INSERT` / `BEFORE UPDATE` |
| **R04** | Máximo 25 jugadores por equipo | `TRG_MAX_JUGADORES_EQUIPO_INS`, `TRG_MAX_JUGADORES_EQUIPO_UPD` | Triggers en `Pertenece_Equipo` |
| **R05** | Sesión en un campo activo | `TRG_SESION_INS`, `TRG_SESION_UPD` | Triggers en `Sesiones_Entrenamiento` |
| **R06** | Grupo y temporada únicos | `UQ_EQUIPO_GRUPO_TEMP` | `UNIQUE` en `Equipos` |
| **R07** | Jerarquía completa y disjunta | `CHK_TIPO_USUARIO`, `TRG_TIPO_USUARIO_UPD`, `TRG_DISJUNCION_JUGADOR_INS/_UPD`, `TRG_DISJUNCION_GESTOR_INS/_UPD`, `PR_REGISTRAR_JUGADOR`, `PR_REGISTRAR_GESTOR` | `CHECK`, triggers y procedimientos con transacción |
| **R08** | La sesión termina después de empezar | `CHK_FECHAS_SESION` | `CHECK` en `Sesiones_Entrenamiento` |
| **R09** | `fechaAcude` es el día de la sesión | `TRG_VALIDAR_PARTICIPACION_INS`, `TRG_VALIDAR_PARTICIPACION_UPD`, `TRG_SESION_UPD` | Triggers |
| Composición *hace* | Al borrar un equipo se borran sus sesiones | `FK_SESION_EQUIPO ... ON DELETE CASCADE` | Clave ajena |
| Email único (R.I.01) | Dos usuarios no comparten email | `UQ_USUARIO_EMAIL` | `UNIQUE` en `Usuarios` |
| Importe positivo (R.I.07) | El importe de un pago es mayor que 0 | `CHK_IMPORTE_PAGO` | `CHECK` en `Pagos` |
| Enumerado `Estado` (R.I.08) | Solo ACTIVO o INACTIVO | `CHK_ESTADO_CAMPO` | `CHECK` en `Campos` |

### 8.2. Requisitos vs. código SQL

| Requisito | Elementos SQL |
| :--- | :--- |
| **R.F.01.** Registrar los pagos de un jugador | Tabla `Pagos`, `CHK_IMPORTE_PAGO`, `FN_TIENE_PAGO_CORRIENTE`, consulta 1 (total pagado), `PR_INFORME_MOROSIDAD` |
| **R.F.02.** Gestionar los equipos y sus jugadores | Tablas `Equipos` y `Pertenece_Equipo`, `UQ_EQUIPO_GRUPO_TEMP`, `TRG_MAX_JUGADORES_EQUIPO_INS/_UPD`, consulta 1 |
| **R.F.03.** Registrar sesiones y participaciones | Tablas `Sesiones_Entrenamiento` y `Participaciones`, `PR_REGISTRAR_PARTICIPACION`, `TRG_VALIDAR_PARTICIPACION_INS/_UPD`, `FN_RENDIMIENTO_MEDIO`, consultas 2 y 3 |
| **R.F.04.** Alquilar campos deportivos | Tabla `Campos`, `CHK_ESTADO_CAMPO`, `TRG_SESION_INS/_UPD`, consulta 2 |
| **R.N.F. 01.** Contraseñas seguras | `SHA2(p_password, 256)` en `PR_REGISTRAR_JUGADOR` y `PR_REGISTRAR_GESTOR` |
| **R.N.F. 02.** Control automático de fallos | Todos los `CHECK`, `UNIQUE` y triggers anteriores, que devuelven un error con `SIGNAL SQLSTATE '45000'` |

### 8.3. Consultas, funciones y procedimientos

| Elemento SQL | Script | Enunciado |
| :--- | :--- | :--- |
| `FN_TIENE_PAGO_CORRIENTE` | 2 | Dado un jugador y una fecha, devolver 1 si el jugador tiene algún pago en ese mes y año, y 0 si no. |
| `FN_RENDIMIENTO_MEDIO` | 2 | Dado un jugador, devolver la media de `Rendimiento` de sus participaciones (0 si no tiene ninguna). |
| `PR_REGISTRAR_JUGADOR` | 2 | Dar de alta a un jugador como Usuario y como Jugador a la vez, o no darlo de alta. |
| `PR_REGISTRAR_GESTOR` | 2 | Dar de alta a un gestor como Usuario y como Gestor a la vez, o no darlo de alta. |
| `PR_REGISTRAR_PARTICIPACION` | 2 | Registrar que un jugador acude a una sesión en una fecha y con un rendimiento. |
| Consulta 1 | 3 | Listar todos los jugadores con el grupo y la temporada de su equipo, el total que han pagado y su rendimiento medio. |
| Consulta 2 | 3 | Listar las sesiones por orden de fecha, con el campo, su estado, el gestor que lo alquila y el equipo que entrena. |
| Consulta 3 | 3 | Listar las participaciones por sesión, con el día, el equipo, el jugador, la fecha en que acudió y su rendimiento. |
| `PR_INFORME_MOROSIDAD` (cursor) | 3 | Mostrar los jugadores con equipo que no han pagado el mes actual, con su equipo y su teléfono. |
| `PR_EJECUTAR_ESCENARIOS` | 5 | Ejecutar los escenarios del apartado 5.2 y mostrar si cada uno se acepta o qué error devuelve. |

-- fin entregable 3 --

## Referencias

* Apuntes de la asignatura Introducción a la Ingeniería del Software y los Sistemas de Información I (IISSI 1), temas 2 a 13, curso 2026/2027.
* MariaDB Foundation. *MariaDB Knowledge Base*: CREATE TABLE, CREATE PROCEDURE, CREATE FUNCTION, CREATE TRIGGER, SIGNAL y cursores. https://mariadb.com/kb/
* Object Management Group. *Unified Modeling Language (UML), versión 2.5.1*. https://www.omg.org/spec/UML/
* Object Management Group. *Object Constraint Language (OCL), versión 2.4*. https://www.omg.org/spec/OCL/
* Mermaid. *Class diagrams*. https://mermaid.js.org/syntax/classDiagram.html
