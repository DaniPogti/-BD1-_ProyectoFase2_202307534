const { sql, poolPromise } = require('../config/db');

exports.getAll = async (req, res) => {
    try {
        const pool = await poolPromise;
        const result = await pool.request().query('SELECT * FROM empleado');
        res.json(result.recordset);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

exports.getById = async (req, res) => {
    try {
        const pool = await poolPromise;
        const result = await pool.request()
            .input('id', sql.Int, req.params.id)
            .query('SELECT * FROM empleado WHERE id_empleado = @id');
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
        
        let query = 'INSERT INTO empleado (';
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
        res.status(500).json({ error: err.message });
    }
};

exports.update = async (req, res) => {
    try {
        const pool = await poolPromise;
        const request = pool.request();
        request.input('id', sql.Int, req.params.id);
        
        let query = 'UPDATE empleado SET ';
        const keys = Object.keys(req.body);
        
        keys.forEach((key, index) => {
            request.input(key, req.body[key]);
            query += key + ' = @' + key + (index < keys.length - 1 ? ', ' : ' ');
        });
        query += 'WHERE id_empleado = @id';
        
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
            .input('id', sql.Int, req.params.id)
            .query('DELETE FROM empleado WHERE id_empleado = @id');
        res.json({ message: 'Eliminado exitosamente' });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};
