const express = require('express');
const router = express.Router();
const postController = require('../controllers/postController');
const { auth } = require('../middleware/auth');

router.post('/', auth, postController.createPost);
router.get('/', auth, postController.getAllPosts);
router.get('/:id', auth, postController.getPostById);
router.delete('/:id', auth, postController.deletePost);
router.post('/:id/like', auth, postController.likePost);
router.delete('/:id/like', auth, postController.unlikePost);
router.get('/:id/comments', auth, postController.getPostComments);
router.post('/:id/comments', auth, postController.addComment);

module.exports = router;
