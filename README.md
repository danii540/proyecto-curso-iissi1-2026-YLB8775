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

#### Escenario 1: Participación válida (caso correcto)

**Descripción:** el gestor Marta alquila el campo "Polideportivo Norte" (activo). El jugador Lucas pertenece al equipo Alevín A y pagó en noviembre. Se registra una sesión del equipo en ese campo y Lucas participa con un rendimiento de 8.

- **Precondiciones:** Lucas pertenece a Alevín A y tiene un pago con fecha de noviembre de 2026.
- **Acción:** registrar la sesión del 10/11/2026 y la participación de Lucas.
- **Resultado esperado:** operación aceptada, se cumplen R01–R05.

```mermaid
classDiagram
direction LR
class g1["g1 : Gestor"] {
  nombre = Marta Ruiz
  telefono = 600111222
}
class c1["c1 : Campo"] {
  ubicacion = Polideportivo Norte
  estado = activo
}
class eq1["eq1 : Equipo"] {
  grupo = Alevin A
  temporada = 2026/27
}
class j1["j1 : Jugador"] {
  nombre = Lucas Gil
  fechaNacimiento = 2015-04-12
}
class pg1["pg1 : Pago"] {
  importe = 30.00
  fecha = 2026-11-02
}
class s1["s1 : SesionEntrenamiento"] {
  fechaHoraInicio = 2026-11-10 18h00
  fechaHoraFin = 2026-11-10 19h30
}
class p1["p1 : Participacion"] {
  fechaAcude = 2026-11-10
  Rendimiento = 8
}
g1 -- c1 : alquila
eq1 -- j1 : juega en
j1 -- pg1 : realiza
eq1 *-- s1 : hace
s1 -- c1 : se ubica en
j1 -- s1 : entrena
p1 .. j1
p1 .. s1
```

#### Escenario 2: Jugador sin pago del mes (viola R01 y R03)

**Descripción:** la jugadora Ana solo tiene un pago de octubre y se intenta registrar su participación en una sesión de noviembre.

- **Precondiciones:** Ana pertenece a Alevín A; su último pago es del 03/10/2026.
- **Acción:** registrar la sesión del 10/11/2026 con la participación de Ana.
- **Resultado esperado:** operación **rechazada** (R01 y R03).

```mermaid
classDiagram
direction LR
class eq1["eq1 : Equipo"] {
  grupo = Alevin A
  temporada = 2026/27
}
class j2["j2 : Jugador"] {
  nombre = Ana Soto
}
class pg2["pg2 : Pago"] {
  importe = 30.00
  fecha = 2026-10-03
}
class s1["s1 : SesionEntrenamiento"] {
  fechaHoraInicio = 2026-11-10 18h00
  fechaHoraFin = 2026-11-10 19h30
}
class p2["p2 : Participacion"] {
  fechaAcude = 2026-11-10
  Rendimiento = 7
}
eq1 -- j2 : juega en
j2 -- pg2 : realiza
eq1 *-- s1 : hace
p2 .. j2
p2 .. s1
note for p2 "INVALIDA: no existe pago de noviembre (R01, R03)"
```

#### Escenario 3: Rendimiento fuera de rango (viola R02)

**Descripción:** se intenta guardar un rendimiento de 11 para Lucas.

- **Precondiciones:** Lucas pertenece al equipo y tiene el pago de noviembre.
- **Acción:** registrar la participación con `Rendimiento = 11`.
- **Resultado esperado:** operación **rechazada** (R02). Con valores como 0, 5 o 10 se aceptaría.

```mermaid
classDiagram
direction LR
class j1["j1 : Jugador"] {
  nombre = Lucas Gil
}
class s1["s1 : SesionEntrenamiento"] {
  fechaHoraInicio = 2026-11-10 18h00
}
class p3["p3 : Participacion"] {
  fechaAcude = 2026-11-10
  Rendimiento = 11
}
p3 .. j1
p3 .. s1
note for p3 "INVALIDA: Rendimiento fuera de 0..10 (R02)"
```

#### Escenario 4: Jugador de otro equipo (viola R04)

**Descripción:** Pablo pertenece al equipo Cadete B, pero se intenta registrar su participación en una sesión de Alevín A.

- **Precondiciones:** Pablo tiene el pago de noviembre pero no pertenece a Alevín A.
- **Acción:** registrar la participación de Pablo en la sesión `s1`.
- **Resultado esperado:** operación **rechazada** (R04).

```mermaid
classDiagram
direction LR
class eq1["eq1 : Equipo"] {
  grupo = Alevin A
  temporada = 2026/27
}
class eq2["eq2 : Equipo"] {
  grupo = Cadete B
  temporada = 2026/27
}
class j3["j3 : Jugador"] {
  nombre = Pablo Ruiz
}
class s1["s1 : SesionEntrenamiento"] {
  fechaHoraInicio = 2026-11-10 18h00
}
class p4["p4 : Participacion"] {
  fechaAcude = 2026-11-10
  Rendimiento = 6
}
eq2 -- j3 : juega en
eq1 *-- s1 : hace
p4 .. j3
p4 .. s1
note for p4 "INVALIDA: j3 no pertenece a eq1 (R04)"
```

#### Escenario 5: Equipo completo (viola el máximo de 25 jugadores)

**Descripción:** el equipo Infantil A ya tiene 25 jugadores y se intenta asignar un jugador número 26.

- **Precondiciones:** `eq3` tiene 25 jugadores asociados.
- **Acción:** asociar al jugador `j26` con `eq3`.
- **Resultado esperado:** operación **rechazada** (R05).

```mermaid
classDiagram
direction LR
class eq3["eq3 : Equipo"] {
  grupo = Infantil A
  temporada = 2026/27
}
class j1_25["j1..j25 : Jugador (25 instancias)"]
class j26["j26 : Jugador"] {
  nombre = Iker Mora
}
eq3 -- j1_25 : juega en
eq3 -- j26 : juega en
note for j26 "INVALIDA: superaria el maximo de 25 (R05)"
```

---

## 6. Matrices de trazabilidad

Matriz entre los elementos del modelo conceptual y los requisitos. Por legibilidad se divide en tres tablas (entidades, asociaciones y restricciones) con las mismas filas.

> Los requisitos de información están numerados RI-01…RI-05, RI-08, RI-09 y RI-10, tal como aparecen en el catálogo.

### 6.1. Requisitos vs. entidades

| | Usuario | Jugador | Gestor | Equipo | Pago | SesionEntrenamiento | Participación | Campo | Estado |
|---|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| **RF-01** | | X | | | X | | | | |
| **RF-02** | | X | | X | | | | | |
| **RF-03** | | X | | X | X | X | X | X | |
| **RF-04** | | | X | | | | | X | X |
| **RI-01** | X | X | X | | | | | | |
| **RI-02** | X | X | | X | X | X | X | | |
| **RI-03** | X | | X | | | | | X | |
| **RI-04** | | X | | X | | | | | |
| **RI-05** | | X | | X | | X | X | X | |
| **RI-08** | | X | | | | X | X | | |
| **RI-09** | | X | | | X | | | | |
| **RI-10** | | | X | | | | | X | X |
| **RN-01** | | X | | | X | X | X | | |
| **RN-02** | | | | | | | X | | |
| **RN-03** | | X | | | X | X | | | |
| **RN-04** | | X | | X | | X | X | | |
| **RNF-01** | X | | | | | | | | |
| **RNF-02** | | | | X | | | X | | |

### 6.2. Requisitos vs. asociaciones

| | Generalización Usuario | realiza (Jugador–Pago) | juega en (Jugador–Equipo) | hace (Equipo–Sesión) | entrena (Jugador–Sesión) | alquila (Gestor–Campo) | se ubica en (Sesión–Campo) |
|---|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| **RF-01** | | X | | | | | |
| **RF-02** | | | X | | | | |
| **RF-03** | | X | X | X | X | | X |
| **RF-04** | | | | | | X | |
| **RI-01** | X | | | | | | |
| **RI-02** | X | X | X | | X | | |
| **RI-03** | X | | | | | X | |
| **RI-04** | | | X | | | | |
| **RI-05** | | | | X | X | | X |
| **RI-08** | | | | | X | | |
| **RI-09** | | X | | | | | |
| **RI-10** | | | | | | X | |
| **RN-01** | | X | | | X | | |
| **RN-02** | | | | | X | | |
| **RN-03** | | X | | | X | | |
| **RN-04** | | | X | X | X | | |
| **RNF-01** | | | | | | | |
| **RNF-02** | | | | | | | |

### 6.3. Requisitos vs. restricciones

| | R01 Pago mensual | R02 Rango rendimiento | R03 Pago corriente | R04 Pertenencia al equipo | R05 Máx. 25 jugadores | R07 Completa y disjunta |
|---|:-:|:-:|:-:|:-:|:-:|:-:|
| **RF-01** | X | | | | | |
| **RF-02** | | | | | X | |
| **RF-03** | X | X | X | X | | |
| **RF-04** | | | | | | |
| **RI-01** | | | | | | X |
| **RI-02** | | | | | | |
| **RI-03** | | | | | | |
| **RI-04** | | | | | X | |
| **RI-05** | | | X | | | |
| **RI-08** | X | X | | X | | |
| **RI-09** | X | | | | | |
| **RI-10** | | | | | | |
| **RN-01** | X | | | | | |
| **RN-02** | | X | | | | |
| **RN-03** | | | X | | | |
| **RN-04** | | | | X | | |
| **RNF-01** | | | | | | |
| **RNF-02** | | X | | | X | |

-- fin entregable 2 --

## 7. Modelo relacional en 3FN

### 7.1. Relaciones obtenidas al aplicar la transformación del modelo conceptual

A partir de las reglas de transformación del Modelo Conceptual (MC) al Modelo Relacional, se obtienen las siguientes tablas normalizadas en Tercera Forma Normal (3FN):

* **Usuarios** (<u>id_usuario</u>, email, password, nombre, telefono, tipo_usuario)
  * `email`: `UNIQUE`, `NOT NULL` (clave alternativa).
  * `tipo_usuario`: `CHECK (tipo_usuario IN ('JUGADOR', 'GESTOR'))`.
* **Jugadores** (<u>id_usuario</u>, fecha_nacimiento)
  * `id_usuario`: `FOREIGN KEY` → `Usuarios(id_usuario)` `ON DELETE CASCADE`.
* **Gestores** (<u>id_usuario</u>)
  * `id_usuario`: `FOREIGN KEY` → `Usuarios(id_usuario)` `ON DELETE CASCADE`.
* **Campos** (<u>id_campo</u>, ubicacion, estado, id_gestor)
  * `estado`: `CHECK (estado IN ('ACTIVO', 'INACTIVO'))`.
  * `id_gestor`: `FOREIGN KEY` → `Gestores(id_usuario)` (representa la asociación *alquila* 1:N).
* **Equipos** (<u>id_equipo</u>, grupo, temporada)
  * `(grupo, temporada)`: `UNIQUE` (clave alternativa que garantiza la unicidad del equipo, **R06**).
* **Pertenece_Equipo** (<u>id_jugador, id_equipo</u>)
  * `id_jugador`: `FOREIGN KEY` → `Jugadores(id_usuario)` `ON DELETE CASCADE`.
  * `id_equipo`: `FOREIGN KEY` → `Equipos(id_equipo)` `ON DELETE CASCADE`.
* **Pagos** (<u>id_pago</u>, importe, fecha, id_jugador)
  * `importe`: `CHECK (importe > 0)`.
  * `id_jugador`: `FOREIGN KEY` → `Jugadores(id_usuario)` `ON DELETE CASCADE`.
* **Sesiones_Entrenamiento** (<u>id_sesion</u>, fecha_hora_inicio, fecha_hora_fin, id_equipo, id_campo)
  * `id_equipo`: `FOREIGN KEY` → `Equipos(id_equipo)`.
  * `id_campo`: `FOREIGN KEY` → `Campos(id_campo)`.
* **Participaciones** (<u>id_jugador, id_sesion</u>, fecha_acude, rendimiento)
  * `id_jugador`: `FOREIGN KEY` → `Jugadores(id_usuario)`.
  * `id_sesion`: `FOREIGN KEY` → `Sesiones_Entrenamiento(id_sesion)` `ON DELETE CASCADE`.
  * `rendimiento`: `CHECK (rendimiento >= 0 AND rendimiento <= 10)`.

### 7.2. Justificación de la estrategia de transformación de jerarquías

En el modelo conceptual se identifica una jerarquía de especialización **completa y disjunta** (`{complete, disjoint}`, **R07**) en la que la superclase `Usuario` se especializa en `Jugador` y `Gestor`.

Para su paso al modelo relacional se ha seleccionado la **estrategia de tabla para la superclase y tablas para cada subclase (Opción A / Relación por clase)** por los siguientes motivos:

1. **Integridad referencial por rol:** Tanto `Jugador` como `Gestor` mantienen asociaciones exclusivas en el dominio (`Jugador` con `Pagos`, `Equipos` y `Participaciones`; `Gestor` con `Campos`). Separar las subclases permite definir claves ajenas específicas a cada tabla hija, impidiendo a nivel estructural que un gestor pueda ser inscrito en un equipo o que un jugador alquile un campo.
2. **Ausencia de valores nulos:** Evita almacenar atributos exclusivos de una subclase (como `fecha_nacimiento`) con valores `NULL` en las filas correspondientes al otro perfil.
3. **Garantía de disyunción y completitud:** Mediante el atributo discriminante `tipo_usuario` en `Usuarios`, los triggers de validación (`TRG_DISJUNCION_JUGADOR` y `TRG_DISJUNCION_GESTOR`) y los procedimientos de alta (`PR_REGISTRAR_JUGADOR` y `PR_REGISTRAR_GESTOR`), se asegura que todo usuario pertenezca exactamente a una de las dos subclases.

---

## 8. Matriz de trazabilidad MC / SQL

| ID Restricción MC | Descripción de la restricción | Elemento SQL que la implementa | Tipo de mecanismo |
| :--- | :--- | :--- | :--- |
| **R01** | El jugador debe tener realizado el pago del mes en el que acude a la sesión. | `TRG_VALIDAR_PARTICIPACION` + `FN_TIENE_PAGO_CORRIENTE` | Trigger (`BEFORE INSERT OR UPDATE`) y Función |
| **R02** | El rendimiento debe estar entre 0 y 10. | `CHK_RENDIMIENTO` | Restricción `CHECK` en `Participaciones` |
| **R03** | No se puede registrar participación si el jugador no tiene el pago corriente del mes de la sesión. | `TRG_VALIDAR_PARTICIPACION` + `FN_TIENE_PAGO_CORRIENTE` | Trigger (`BEFORE INSERT OR UPDATE`) y Función |
| **R04** | Un jugador solo puede participar en sesiones de equipos a los que pertenece. | `TRG_VALIDAR_PARTICIPACION` | Trigger (`BEFORE INSERT OR UPDATE`) |
| **R05** | Un equipo no puede tener más de 25 jugadores. | `TRG_MAX_JUGADORES_EQUIPO` | Trigger (`BEFORE INSERT` en `Pertenece_Equipo`) |
| **R06** | Un equipo se identifica de forma única por `(grupo, temporada)`. | `UQ_EQUIPO_GRUPO_TEMP` | Restricción `UNIQUE` en `Equipos` |
| **R07** | La especialización de `Usuario` en `Jugador` y `Gestor` es completa y disjunta. | `CHK_TIPO_USUARIO`, `TRG_DISJUNCION_JUGADOR`, `TRG_DISJUNCION_GESTOR` | `CHECK` + Triggers en subclases |
| **R08** | La sesión debe terminar después de empezar (`fechaHoraFin > fechaHoraInicio`). | `CHK_FECHAS_SESION` | Restricción `CHECK` en `Sesiones_Entrenamiento` |
| **Extra** | Solo se pueden programar sesiones en campos con estado `'ACTIVO'`. | `TRG_CAMPO_ACTIVO` | Trigger (`BEFORE INSERT OR UPDATE` en `Sesiones_Entrenamiento`) |



-- fin entregable 3 --

## Referencias


