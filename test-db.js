const sql = require('mssql');
const config = {
    user: 'sa',
    password: 'Portillo2026*',
    server: 'localhost',
    database: 'ComercialLaEstrella',
    options: {
        encrypt: false,
        trustServerCertificate: true,
        enableArithAbort: true
    },
    port: 1433
};
sql.connect(config).then(pool => {
    console.log('Connected!');
    process.exit(0);
}).catch(err => {
    console.error('Error:', err);
    process.exit(1);
});
