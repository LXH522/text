const express = require('express');
const router = express.Router();
const circleController = require('../controllers/circleController');
const { auth } = require('../middleware/auth');

router.post('/', auth, circleController.createCircle);
router.get('/', auth, circleController.getAllCircles);
router.get('/:id', auth, circleController.getCircleById);
router.post('/:id/join', auth, circleController.joinCircle);
router.post('/:id/leave', auth, circleController.leaveCircle);
router.get('/:id/members', auth, circleController.getCircleMembers);

module.exports = router;
