require('dotenv').config();
const express = require('express');
const cors = require('cors');

const app = express();
app.use(cors());
app.use(express.json());

// Rutas
const entidades = ['cliente', 'producto', 'tienda', 'empleado', 'venta', 'pago', 'desglose_venta'];
entidades.forEach(entidad => {
    app.use('/api/' + entidad + 's', require('./routes/' + entidad + 'Routes'));
});
app.use('/api/reportes', require('./routes/reportesRoutes'));

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
    console.log(`Servidor corriendo en el puerto ${PORT}`);
});
