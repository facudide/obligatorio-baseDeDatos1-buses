# Sistema de venta de pasajes — Base de Datos 1

Modelado y consultas SQL para un sistema de venta de pasajes de bus, desarrollado como obligatorio de la materia Base de Datos 1 en Universidad ORT Uruguay.

## Descripción

El sistema modela la venta de pasajes de una empresa de buses turísticos: turistas que compran pasajes asociados a un destino y un asiento específico, categorías de turista con beneficios, y la relación entre terminales, departamentos y los buses que cubren cada trayecto.

## Modelo Entidad-Relación

![Diagrama MER](screenshots/mer.png)

## Contenido

- **`buses.sql`** — script único con la creación completa de la base (DDL), datos de ejemplo consistentes (DML) y las 5 consultas SQL requeridas por la letra.

## Diseño y restricciones implementadas

- Claves primarias compuestas donde corresponde (por ejemplo, `Asiento` se identifica por bus + fila + letra, no por bus solamente)
- Restricciones no estructurales de la letra implementadas como `CHECK` constraints: longitud mínima de contraseña, terminales de origen y destino distintas, fecha de nacimiento anterior a la actual, valores válidos para el estado del pasaje
- Fechas en formato ISO (`YYYY-MM-DD`) para evitar ambigüedad entre configuraciones regionales

## Consultas incluidas

1. Cantidad de pasajes comprados por cada turista
2. Buses con más de 35 asientos que no viajan al día siguiente
3. Turistas que compraron más de 5 pasajes
4. Pasajeros y su asiento asignado para un destino puntual
5. Cantidad de pasajes por viaje, comprados por un turista en un rango de fechas

## Capturas

### Consultas ejecutándose en SQL Server Management Studio
![Consultas ejecutadas](screenshots/consultas.png)

## Nota sobre el proceso

Esta versión corrige varios errores de la entrega original detectados al revisar el proyecto en profundidad para el portfolio: referencias de clave foránea apuntando a la tabla incorrecta, orden de creación de tablas, sintaxis inválida y una clave primaria mal definida que impedía cargar más de un asiento por bus. El proceso de encontrar y corregir estos errores terminó siendo un buen ejercicio de repaso de integridad referencial y restricciones en SQL Server.

## Autores

- [Facundo Dide](https://github.com/facudide)
- Richard Osorio

Proyecto desarrollado en equipo como obligatorio de la materia Base de Datos 1, Universidad ORT Uruguay.
