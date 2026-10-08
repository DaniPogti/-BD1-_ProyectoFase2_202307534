const express = require('express');
const router = express.Router();
const controller = require('../controllers/desglose_ventaController');

router.get('/', controller.getAll);
router.get('/:venta_id/:producto_id', controller.getById);
router.post('/', controller.create);
router.put('/:venta_id/:producto_id', controller.update);
router.delete('/:venta_id/:producto_id', controller.delete);

module.exports = router;
