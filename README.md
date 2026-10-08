# Proyecto Fase 2 - Bases de Datos 1

## Estudiante
**Carnet:** 202307534

## Descripción del Proyecto
Este proyecto es la continuación de la Fase 1 del curso de Bases de Datos 1. Consiste en la implementación de un backend (API REST) utilizando Node.js y Express, el cual se conecta a una base de datos Microsoft SQL Server 2022 dockerizada. 

El objetivo principal es exponer las entidades del modelo "Comercial La Estrella" de manera que la manipulación de datos se realice estrictamente a través de la API REST, mientras que las reglas de negocio críticas, como el manejo de inventario y los estados de venta, han sido delegadas completamente al motor de base de datos a través de **Triggers y Vistas Analíticas**.

## Requisitos Previos
* Docker y Docker Compose
* Node.js (v18 o superior)
* Postman (para pruebas)

## Instrucciones de Ejecución

1. **Levantar el contenedor de la Base de Datos:**
   Ejecuta el siguiente comando en la raíz del proyecto para descargar la imagen de SQL Server y ejecutar el script `init.sql` que crea la estructura automáticamente:
   ```bash
   docker-compose up -d
   ```

2. **Instalar dependencias de Node.js:**
   Abre una terminal en la raíz del proyecto y ejecuta:
   ```bash
   npm install
   ```

3. **Levantar la API REST:**
   Una vez instaladas las dependencias, inicia el servidor con:
   ```bash
   npm start
   ```
   *(También puedes usar `node src/index.js`)*. El servidor se ejecutará en `http://localhost:3000`.

## Pruebas en Postman (Fase 4)
En la carpeta raíz se encuentra el archivo `Coleccion_Pruebas_Postman.json`. Puedes importarlo directamente en tu cliente Postman.
Contiene los 3 flujos exactos requeridos por el enunciado:

1. **Escenario de Inventario (Fallo):** Inserta un detalle de venta solicitando más cantidad de la que existe en el catálogo. Verás que la API devuelve un código **HTTP 400 Bad Request** con el mensaje `"Stock insuficiente"`.
2. **Escenario de Inventario (Éxito):** Inserta una cantidad de producto dentro de la existencia disponible. La petición será exitosa y el trigger en el motor descontará automáticamente el stock.
3. **Escenario de Estado de Venta:** Realiza peticiones POST simulando pagos fraccionados o completos a una venta. Una vez el monto pagado sea igual o mayor al total del desglose de venta, la base de datos actualizará automáticamente el estado a `"PAGADA"`.

## Evidencias de los Triggers
Los triggers garantizan las reglas de negocio descritas. Su código está incluido dentro del `init.sql`:
* `Insert_Detalle`: Encargado de hacer la validación de la variable `existencia_actual` en `catalogo_producto`. Si la cantidad supera la existencia, efectúa un `RAISERROR` y `ROLLBACK`. Si pasa la validación, hace un `UPDATE` reduciendo la existencia.
* `Insert_Pago`: Se dispara al recibir un nuevo `pago`. Compara la suma de los montos de la tabla `pago` con la suma de `subtotal` en `desglose_venta`. Si se ha cubierto el monto total, realiza un `UPDATE` de la venta pasándola a estado `'PAGADA'`.

*(Nota: Añade capturas de pantalla de la ejecución de Postman en este documento antes de la entrega final según te sea requerido por tu tutor).*

## Empaquetado
Toda la solución se comprimirá bajo el formato `[BD1]_ProyectoFase2_202307534.zip` para la entrega.