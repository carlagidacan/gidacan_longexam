const express = require('express');
const { getItems, createItem, updateItem, toggleItemStatus, getItemByName } = require('../controllers/itemController');

const router = express.Router();

router.get('/', getItems);
router.post('/', createItem);
router.put('/:id', updateItem);
router.patch('/:id/toggle', toggleItemStatus);
router.get('/:name', getItemByName);

module.exports = router;