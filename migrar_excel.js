const xlsx = require('xlsx');
const { sql, poolPromise } = require('./src/config/db');

const mappings = {
    'PAIS': {'db': 'pais', 'cols': {'ID_PA': 'id_pais', 'NOMBRE_PA': 'nombre'}},
    'DEPARTAMENTO': {'db': 'departamento', 'cols': {'ID_DEP': 'id_departamento', 'NOMBRE_DEP': 'nombre', 'ID_PA': 'pais_id_pais'}},
    'MUNICIPIO': {'db': 'municipio', 'cols': {'ID_MUN': 'id_municipio', 'NOMBRE_MUN': 'nombre', 'ID_DEP': 'departamento_id_departamento'}},
    'TIPO_TIENDA': {'db': 'tipo_tienda', 'cols': {'ID_TIP_TIE': 'id_tipo_tienda', 'NOMBRE_TIP_TIE': 'nombre'}},
    'TIPO_IDENTIFICACION': {'db': 'tipo_identificacion', 'cols': {'ID_TIP_IDE': 'id_tipo_identificacion', 'NOMBRE_TIP_IDE': 'nombre'}},
    'CARGO': {'db': 'cargo', 'cols': {'ID_CAR': 'id_cargo', 'NOMBRE_CAR': 'nombre'}},
    'CATEGORIA': {'db': 'categoria', 'cols': {'ID_CAT': 'id_categoria', 'NOMBRE_CAT': 'nombre'}},
    'MARCA': {'db': 'marca', 'cols': {'ID_MAR': 'id_marca', 'NOMBRE_MAR': 'nombre'}},
    'ESTADO_VENTA': {'db': 'estado_venta', 'cols': {'ID_ES_VEN': 'id_estado_venta', 'NOMBRE_ES_VEN': 'nombre'}},
    'METODO_PAGO': {'db': 'metodo_pago', 'cols': {'ID_MET_PAG': 'id_metodo_pago', 'NOMBRE_MET_PAG': 'nombre'}},
    'PERSONA': {'db': 'persona', 'cols': {'ID_PER': 'id_persona', 'NOMBRE_PER': 'nombre', 'APELLIDO_PER': 'apellido', 'TELEFONO': 'telefono', 'CORREO_PER': 'correo', 'DIRECCION_PER': 'direccion', 'ID_MUN': 'municipio_id_municipio'}},
    'TIENDA': {'db': 'tienda', 'cols': {'ID_TI': 'id_tienda', 'NOMBRE_TI': 'nombre', 'DIRECCION_TI': 'direccion', 'TELEFONO_TI': 'telefono', 'ID_MUN': 'municipio_id_municipio', 'ID_TIP_TIE': 'tipo_tienda_id_tipo_tienda'}},
    'EMPLEADO': {'db': 'empleado', 'cols': {'ID_EMP': 'id_empleado', 'FECHA_CONTRATACION': 'fecha_contratacion', 'ID_PER': 'persona_id_persona', 'ID_CAR': 'cargo_id_cargo', 'ID_TI': 'tienda_id_tienda'}},
    'CLIENTE': {'db': 'cliente', 'cols': {'ID_CLI': 'id_cliente', 'NUMERO_IDENTIFICACION': 'num_identificacion', 'ID_PER': 'persona_id_persona', 'ID_TIP_IDE': 'id_tipo_ident'}},
    'PRODUCTO': {'db': 'producto', 'cols': {'ID_PRO': 'id_producto', 'NOMBRE_PRO': 'nombre', 'DESCRIPCION_PRO': 'descripcion', 'ID_CAT': 'categoria_id_categoria', 'ID_MAR': 'marca_id_marca'}},
    'CATALOGO_PRODUCTO': {'db': 'catalogo_producto', 'cols': {'PRECIO_VIGENTE_CAT_PRO': 'precio_vigente', 'EXISTENCIA_ACTUAL_CAT_PRO': 'existencia_actual', 'ID_TI': 'tienda_id_tienda', 'ID_PRO': 'producto_id_producto'}},
    'VENTA': {'db': 'venta', 'cols': {'ID_VEN': 'id_venta', 'FECHA_VEN': 'fecha', 'ID_TI': 'tienda_id_tienda', 'ID_EMP': 'empleado_id_empleado', 'ID_CLI': 'cliente_id_cliente', 'ID_ES_VEN': 'estado_venta_id_estado_venta'}},
    'DESGLOSE_VENTA': {'db': 'desglose_venta', 'cols': {'CANTIDAD_DES_VEN': 'cantidad', 'PRECIO_UNITARIO_DES_VEN': 'precio_unitario', 'SUBTOTAL_DES_VEN': 'subtotal', 'ID_VEN': 'venta_id_venta', 'ID_PRO': 'producto_id_producto'}},
    'PAGO': {'db': 'pago', 'cols': {'ID_PAG': 'id_pago', 'MONTO_PAG': 'monto_pago', 'ID_VEN': 'venta_id_venta', 'ID_MET_PAG': 'metodo_pago_id_metodo_pago'}}
};

const ordenInsercion = [
    'PAIS', 'DEPARTAMENTO', 'MUNICIPIO', 'TIPO_TIENDA', 'TIENDA', 
    'TIPO_IDENTIFICACION', 'CARGO', 'CATEGORIA', 'MARCA', 'ESTADO_VENTA', 
    'METODO_PAGO', 'PERSONA', 'EMPLEADO', 'CLIENTE', 'PRODUCTO', 
    'CATALOGO_PRODUCTO', 'VENTA', 'DESGLOSE_VENTA', 'PAGO'
];

async function migrarDatos() {
    try {
        console.log('Conectando a SQL Server...');
        const pool = await poolPromise;
        
        console.log('Apagando Triggers para evitar errores de inventario...');
        await pool.request().query(`
            DISABLE TRIGGER Insert_Detalle ON desglose_venta;
            DISABLE TRIGGER Insert_Pago ON pago;
        `);

        console.log('Leyendo Excel...');
        const workbook = xlsx.readFile('dataset_comercial_la_estrella.xlsx', { cellDates: true });

        for (const sheetName of ordenInsercion) {
            const sheet = workbook.Sheets[sheetName];
            if (!sheet) continue;
            
            const data = xlsx.utils.sheet_to_json(sheet);
            const mapInfo = mappings[sheetName];
            
            console.log(`Insertando ${data.length} registros en la tabla: ${mapInfo.db}...`);
            
            for (const row of data) {
                const request = pool.request();
                let cols = [];
                let params = [];
                
                for (const [excelCol, dbCol] of Object.entries(mapInfo.cols)) {
                    let valor = row[excelCol];

                    // --- TRANSFORMACIÓN Y LIMPIEZA DE DATOS ---
                    // Si la celda en Excel está vacía, inyecta un valor por defecto
                    if (valor === undefined || valor === null || valor === '') {
                        if (dbCol === 'correo') valor = 'sin_correo@email.com';
                        else if (dbCol === 'telefono') valor = '00000000';
                        else if (dbCol === 'direccion') valor = 'Sin dirección';
                        else if (dbCol === 'descripcion') valor = 'Sin descripción';
                        else if (dbCol === 'num_identificacion') valor = '0000000000000';
                        else valor = 0; // Para cualquier número faltante
                    }

                    cols.push(dbCol);
                    params.push(`@${dbCol}`);
                    request.input(dbCol, valor);
                }

                const query = `INSERT INTO ${mapInfo.db} (${cols.join(', ')}) VALUES (${params.join(', ')})`;
                await request.query(query);
            }
        }

        console.log('Reactivando Triggers...');
        await pool.request().query(`
            ENABLE TRIGGER Insert_Detalle ON desglose_venta;
            ENABLE TRIGGER Insert_Pago ON pago;
        `);

        console.log('¡Migración de datos completada con éxito!');
        process.exit(0);

    } catch (error) {
        console.error('Error durante la migración:', error);
        process.exit(1);
    }
}

migrarDatos();