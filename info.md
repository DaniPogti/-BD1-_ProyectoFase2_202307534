### Para la base de datos

* Host: localhost
* Puerto: 1433
* Base de datos: ComercialLaEstrella
* User: sa
* Contraseña: Portillo2026*

### ejecucion docker compose

* docker-compose up -d

### Vistas restricciones 

1. Vista_Ventas_Ubicacion: Muestra la tienda, municipio, departamento, país, cantidad de ventas y total facturado (excluyendo ventas anuladas).

2. Vista_Top_Productos: Muestra el código del producto, nombre, categoría, marca, unidades totales vendidas y monto total generado (excluyendo ventas anuladas).

3. Vista_Saldos_Pendientes: Muestra únicamente las ventas con estado "Registrada", indicando el total de la venta, el monto total pagado (si ya existe algún abono) y la
diferencia (saldo pendiente).

