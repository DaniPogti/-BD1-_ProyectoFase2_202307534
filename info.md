### Para la base de datos

* Host: localhost
* Puerto: 1433
* Base de datos: ComercialLaEstrella
* User: sa
* Contraseña: Portillo2026*

### ejecucion

* docker-compose up -d
* docker-compose down -v
* npm run dev
* node migrar_excel.js
* node src/index.js

### Vistas restricciones 

1. Vista_Ventas_Ubicacion: Muestra la tienda, municipio, departamento, país, cantidad de ventas y total facturado (excluyendo ventas anuladas).

2. Vista_Top_Productos: Muestra el código del producto, nombre, categoría, marca, unidades totales vendidas y monto total generado (excluyendo ventas anuladas).

3. Vista_Saldos_Pendientes: Muestra únicamente las ventas con estado "Registrada", indicando el total de la venta, el monto total pagado (si ya existe algún abono) y la
diferencia (saldo pendiente).

### Reglas de Negocio a nivel de Motor (Triggers):
1. Protección de Inventario (Trigger Insert_Detalle): Al intentar registrar un producto
en una venta a través de la API, el disparador debe verificar si la cantidad solicitada
es mayor a la existencia_actual del producto. Si no hay stock suficiente, el disparador
debe rechazar la transacción (RAISEERROR / ROLLBACK). Si la transacción es
válida, el disparador debe descontar automáticamente la cantidad vendida del
inventario.

2. Estado Automático de Venta (Trigger Insert_Pago): Al registrar un pago asociado
a una venta, el disparador debe sumar todos los pagos de dicha venta. Si la suma
alcanza o supera el monto total de la venta, el motor debe actualizar automáticamente
el estado de la venta a "PAGADA".

npm install express mssql cors dotenv && npm install --save-dev nodemon
npm install mssql@10
