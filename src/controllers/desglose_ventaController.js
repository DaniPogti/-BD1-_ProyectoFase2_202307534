const { sql, poolPromise } = require('../config/db');

exports.getAll = async (req, res) => {
    try {
        const pool = await poolPromise;
        const result = await pool.request().query('SELECT * FROM desglose_venta');
        res.json(result.recordset);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

exports.getById = async (req, res) => {
    try {
        const pool = await poolPromise;
        const result = await pool.request()
            .input('venta_id', sql.Int, req.params.venta_id)
            .input('producto_id', sql.Int, req.params.producto_id)
            .query('SELECT * FROM desglose_venta WHERE venta_id_venta = @venta_id AND producto_id_producto = @producto_id');
        if (result.recordset.length > 0) {
            res.json(result.recordset[0]);
        } else {
            res.status(404).json({ message: 'No encontrado' });
        }
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

exports.create = async (req, res) => {
    try {
        const pool = await poolPromise;
        const request = pool.request();
        
        let query = 'INSERT INTO desglose_venta (';
        let values = 'VALUES (';
        const keys = Object.keys(req.body);
        
        keys.forEach((key, index) => {
            request.input(key, req.body[key]);
            query += key + (index < keys.length - 1 ? ', ' : ') ');
            values += '@' + key + (index < keys.length - 1 ? ', ' : ')');
        });
        
        await request.query(query + values);
        res.status(201).json({ message: 'Creado exitosamente' });
    } catch (err) {
        // validación para atrapar el mensaje del ROLLBACK del Trigger
        if (err.number === 50000 || 
            (err.message && err.message.includes('Stock insuficiente')) ||
            (err.message && err.message.includes('transaction ended in the trigger'))) {
            return res.status(400).json({ error: 'Stock insuficiente' });
        }
        
        console.error("Error en BD:", err);
        
        res.status(500).json({ error: err.message });
    }
};

exports.update = async (req, res) => {
    try {
        const pool = await poolPromise;
        const request = pool.request();
        request.input('venta_id', sql.Int, req.params.venta_id);
        request.input('producto_id', sql.Int, req.params.producto_id);
        
        let query = 'UPDATE desglose_venta SET ';
        const keys = Object.keys(req.body);
        
        keys.forEach((key, index) => {
            request.input(key, req.body[key]);
            query += key + ' = @' + key + (index < keys.length - 1 ? ', ' : ' ');
        });
        query += 'WHERE venta_id_venta = @venta_id AND producto_id_producto = @producto_id';
        
        await request.query(query);
        res.json({ message: 'Actualizado exitosamente' });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

exports.delete = async (req, res) => {
    try {
        const pool = await poolPromise;
        await pool.request()
            .input('venta_id', sql.Int, req.params.venta_id)
            .input('producto_id', sql.Int, req.params.producto_id)
            .query('DELETE FROM desglose_venta WHERE venta_id_venta = @venta_id AND producto_id_producto = @producto_id');
        res.json({ message: 'Eliminado exitosamente' });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};
