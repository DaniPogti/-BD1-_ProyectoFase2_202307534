const sql = require('mssql');
require('dotenv').config();

const config = {
    user: process.env.DB_USER || 'sa',
    password: process.env.DB_PASSWORD || 'Portillo2026*',
    server: process.env.DB_SERVER || 'localhost',
    database: process.env.DB_DATABASE || 'ComercialLaEstrella',
    options: {
        encrypt: false,
        trustServerCertificate: true
    }
};

const poolPromise = new sql.ConnectionPool(config)
    .connect()
    .then(pool => {
        console.log('Conectado a SQL Server');
        return pool;
    })
    .catch(err => console.log('Error de conexión a la base de datos: ', err));

module.exports = { sql, poolPromise };
