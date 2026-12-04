# Proyecto Fase 2 - Bases de Datos 1
**Universidad de San Carlos de Guatemala**
**Facultad de Ingeniería**
**Escuela de Ingeniería en Ciencias y Sistemas**

*   **Nombre:** Daniel Alejandro Portillo Garcia
*   **Carnet:** 202307534
*   **Curso:** Bases de Datos 1
*   **Proyecto:** Comercial La Estrella (Fase 2)

## Descripción del Proyecto
Este proyecto implementa la Fase 2 del sistema para "Comercial La Estrella", utilizando una arquitectura basada en la **separación de responsabilidades**. La persistencia de datos, las reglas de negocio críticas (control de inventario y estados de venta automáticos) y el análisis de información están delegados enteramente a **Microsoft SQL Server 2022** mediante T-SQL (Triggers y Vistas). 

La capa de aplicación está construida como una **API RESTful en Node.js y Express**, la cual interactúa con la base de datos de forma segura, previniendo ataques de inyección SQL mediante la parametrización dinámica de consultas, y actuando como un puente de comunicación estandarizado para operaciones CRUD.

---

## Requisitos Previos
Para ejecutar este proyecto, asegúrese de tener instalado:
*   [Docker Desktop](https://www.docker.com/products/docker-desktop/) (Con el motor en ejecución)
*   [Node.js](https://nodejs.org/) (v14 o superior)
*   [Postman](https://www.postman.com/) (Para importar la colección de pruebas)

---

## Instrucciones de Ejecución

### 1. Levantar el Contenedor de Base de Datos (SQL Server)
El entorno de base de datos está completamente dockerizado. Al iniciar el contenedor, se ejecutará automáticamente el archivo `init.sql`, el cual creará las tablas, insertará los datos iniciales y compilará las vistas y triggers.

1.  Abra una terminal y ubíquese en la raíz del proyecto (donde se encuentra el archivo `docker-compose.yml`).
2.  Ejecute el siguiente comando para levantar la infraestructura en segundo plano:
    ```bash
    docker-compose up -d
    ```
![alt text](image-3.png)
![alt text](image-4.png)

3.  Espere aproximadamente 30-45 segundos para que SQL Server termine de inicializarse y el script `init.sql` complete la creación del esquema.

### 2. Levantar el API REST (Node.js)
1.  En la misma terminal (o en una nueva ubicada en la raíz del proyecto), instale las dependencias necesarias:
    ```bash
    npm install
    ```
2.  Inicie el servidor de desarrollo:
    ```bash
    npm run dev
    ```
![alt text](image-5.png)

    *(Alternativamente puede usar `node src/index.js`)*
3.  Deberá visualizar en la consola el mensaje indicando que el servidor está corriendo en el puerto **4000** y que la conexión a SQL Server fue exitosa.

### 3. Pruebas del API
Se adjunta en este proyecto el archivo `Coleccion_Pruebas_Postman.json`.
1.  Abra Postman y seleccione la opción **Import**.
2.  Cargue el archivo `Coleccion_Pruebas_Postman.json`.
3.  Ejecute los escenarios listados en la colección. Las pruebas ya están configuradas con IDs que coinciden con los datos reales migrados en la Fase 1.

![alt text](image.png)
![alt text](image-1.png)

---

## Arquitectura del API (Rutas CRUD)
El API expone endpoints para realizar operaciones de Crear, Leer, Actualizar y Eliminar sin necesidad de interactuar directamente con la base de datos. La estructura base de las rutas es `http://localhost:4000/api/`:

*   `/clientes`
*   `/productos`
*   `/tiendas`
*   `/empleados`
*   `/ventas`
*   `/pagos`
*   `/desglose_ventas` (Soporta llaves compuestas `/:venta_id/:producto_id`)

---

## Vistas Analíticas
El motor de base de datos realiza el procesamiento pesado de información mediante vistas precompiladas, las cuales el API simplemente consulta y expone a través del controlador de reportes:

1.  **Ventas por Ubicación:** `GET /api/reportes/ventas-ubicacion`
2.  **Top Productos:** `GET /api/reportes/top-productos`
3.  **Saldos Pendientes:** `GET /api/reportes/saldos-pendientes`

![alt text](<Imagenes-Documentacion/image copy 8.png>)
![alt text](<Imagenes-Documentacion/image copy 9.png>)
![alt text](image-2.png)

---

## Evidencia de Funcionamiento (Triggers)

A continuación se presenta la evidencia de la compilación y funcionamiento de los Triggers (Reglas de Negocio a nivel de motor), los cuales aseguran la integridad transaccional de los inventarios y pagos.

### 1. Trigger de Protección de Inventario (`Insert_Detalle`)
Este trigger se dispara al intentar hacer un `INSERT` en la tabla `desglose_venta`. Verifica que la cantidad solicitada no supere la existencia actual. Si no hay stock, genera un error `50000` y hace un `ROLLBACK`. Si hay stock, lo descuenta de la tabla `catalogo_producto`.


### 2. Trigger de Actualización de Estado de Venta (`Insert_Pago`)
Este trigger se dispara al registrar un nuevo abono en la tabla `pago`. Suma todos los pagos asociados a la venta y los compara con el total del desglose. Si el saldo pendiente llega a cero o menos, actualiza automáticamente la tabla `venta` cambiando el ID de estado al correspondiente a "PAGADA".

### 3. Prueba de Intercepción (Stock Insuficiente desde la API)
Evidencia de que el backend captura correctamente la excepción de base de datos lanzada por el Trigger y retorna un estado HTTP 400 Bad Request al cliente.

![alt text](<Imagenes-Documentacion/image copy 2.png>)
![alt text](<Imagenes-Documentacion/image copy 3.png>)
![alt text](<Imagenes-Documentacion/image copy 4.png>)
![alt text](<Imagenes-Documentacion/image copy 5.png>)
![alt text](<Imagenes-Documentacion/image copy 6.png>)
![alt text](<Imagenes-Documentacion/image copy 7.png>)
