const { sql, poolPromise } = require('../config/db');

exports.getVentasUbicacion = async (req, res) => {
    try {
        const pool = await poolPromise;
        const result = await pool.request().query('SELECT * FROM Vista_Ventas_Ubicacion');
        res.json(result.recordset);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

exports.getTopProductos = async (req, res) => {
    try {
        const pool = await poolPromise;
        const result = await pool.request().query('SELECT * FROM Vista_Top_Productos');
        res.json(result.recordset);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

exports.getSaldosPendientes = async (req, res) => {
    try {
        const pool = await poolPromise;
        const result = await pool.request().query('SELECT * FROM Vista_Saldos_Pendientes');
        res.json(result.recordset);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};
