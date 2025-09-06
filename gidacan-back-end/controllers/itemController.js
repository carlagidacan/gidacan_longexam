const Item = require('../models/Item');

const getItems = async (req, res) => {
  try {
    const items = await Item.find();
    res.json({ items });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

const createItem = async (req, res) => {
  try {
    const body = { ...req.body };
    if (typeof body.content === 'string') {
      body.content = body.content.split(/\r?\n|,/).map(s => s.trim()).filter(Boolean);
    }
    const item = await Item.create(body);
    res.status(201).json(item);
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
};

const updateItem = async (req, res) => {
  try {
    const body = { ...req.body };
    if (typeof body.content === 'string') {
      body.content = body.content.split(/\r?\n|,/).map(s => s.trim()).filter(Boolean);
    }
    const item = await Item.findByIdAndUpdate(req.params.id, body, { new: true });
    res.json(item);
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
};

const toggleItemStatus = async (req, res) => {
  try {
    const item = await Item.findById(req.params.id);
    item.isActive = !item.isActive;
    await item.save();
    res.json(item);
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
};

const getItemByName = async (req, res) => {
  try {
    const item = await Item.findOne({ name: req.params.name, isActive: true });
    if (!item) {
      return res.status(404).json({ message: 'Item not found' });
    }
    res.json(item);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

module.exports = { getItems, createItem, updateItem, toggleItemStatus, getItemByName };