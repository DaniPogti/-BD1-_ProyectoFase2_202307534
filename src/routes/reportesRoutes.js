const express = require('express');
const router = express.Router();
const controller = require('../controllers/reportesController');

router.get('/ventas-ubicacion', controller.getVentasUbicacion);
router.get('/top-productos', controller.getTopProductos);
router.get('/saldos-pendientes', controller.getSaldosPendientes);

module.exports = router;
