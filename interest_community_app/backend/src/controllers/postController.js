const pool = require('../config/database');

const createPost = async (req, res) => {
  try {
    const { content, circle_id } = req.body;
    
    const result = await pool.query(
      'INSERT INTO posts (content, user_id, circle_id) VALUES ($1, $2, $3) RETURNING *',
      [content, req.user.id, circle_id]
    );

    const postWithUser = await pool.query(
      'SELECT p.*, u.username, u.avatar_url FROM posts p JOIN users u ON p.user_id = u.id WHERE p.id = $1',
      [result.rows[0].id]
    );

    res.status(201).json(postWithUser.rows[0]);
  } catch (error) {
    console.error('Create post error:', error);
    res.status(500).json({ error: 'Server error' });
  }
};

const getAllPosts = async (req, res) => {
  try {
    const posts = await pool.query(
      'SELECT p.*, u.username, u.avatar_url, COUNT(DISTINCT l.id) as like_count, COUNT(DISTINCT c.id) as comment_count FROM posts p JOIN users u ON p.user_id = u.id LEFT JOIN likes l ON p.id = l.post_id LEFT JOIN comments c ON p.id = c.post_id GROUP BY p.id, u.id ORDER BY p.created_at DESC'
    );
    res.json(posts.rows);
  } catch (error) {
    console.error('Get all posts error:', error);
    res.status(500).json({ error: 'Server error' });
  }
};

const getPostById = async (req, res) => {
  try {
    const post = await pool.query(
      'SELECT p.*, u.username, u.avatar_url, COUNT(DISTINCT l.id) as like_count FROM posts p JOIN users u ON p.user_id = u.id LEFT JOIN likes l ON p.id = l.post_id WHERE p.id = $1 GROUP BY p.id, u.id',
      [req.params.id]
    );

    if (post.rows.length === 0) {
      return res.status(404).json({ error: 'Post not found' });
    }

    res.json(post.rows[0]);
  } catch (error) {
    console.error('Get post error:', error);
    res.status(500).json({ error: 'Server error' });
  }
};

const deletePost = async (req, res) => {
  try {
    const result = await pool.query(
      'DELETE FROM posts WHERE id = $1 AND user_id = $2 RETURNING *',
      [req.params.id, req.user.id]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Post not found or unauthorized' });
    }

    res.json({ message: 'Post deleted successfully' });
  } catch (error) {
    console.error('Delete post error:', error);
    res.status(500).json({ error: 'Server error' });
  }
};

const likePost = async (req, res) => {
  try {
    await pool.query(
      'INSERT INTO likes (post_id, user_id) VALUES ($1, $2) ON CONFLICT DO NOTHING',
      [req.params.id, req.user.id]
    );

    res.json({ message: 'Post liked successfully' });
  } catch (error) {
    console.error('Like post error:', error);
    res.status(500).json({ error: 'Server error' });
  }
};

const unlikePost = async (req, res) => {
  try {
    await pool.query(
      'DELETE FROM likes WHERE post_id = $1 AND user_id = $2',
      [req.params.id, req.user.id]
    );

    res.json({ message: 'Post unliked successfully' });
  } catch (error) {
    console.error('Unlike post error:', error);
    res.status(500).json({ error: 'Server error' });
  }
};

const getPostComments = async (req, res) => {
  try {
    const comments = await pool.query(
      'SELECT c.*, u.username, u.avatar_url FROM comments c JOIN users u ON c.user_id = u.id WHERE c.post_id = $1 ORDER BY c.created_at ASC',
      [req.params.id]
    );

    res.json(comments.rows);
  } catch (error) {
    console.error('Get comments error:', error);
    res.status(500).json({ error: 'Server error' });
  }
};

const addComment = async (req, res) => {
  try {
    const { content } = req.body;
    
    const result = await pool.query(
      'INSERT INTO comments (content, post_id, user_id) VALUES ($1, $2, $3) RETURNING *',
      [content, req.params.id, req.user.id]
    );

    const commentWithUser = await pool.query(
      'SELECT c.*, u.username, u.avatar_url FROM comments c JOIN users u ON c.user_id = u.id WHERE c.id = $1',
      [result.rows[0].id]
    );

    res.status(201).json(commentWithUser.rows[0]);
  } catch (error) {
    console.error('Add comment error:', error);
    res.status(500).json({ error: 'Server error' });
  }
};

module.exports = { createPost, getAllPosts, getPostById, deletePost, likePost, unlikePost, getPostComments, addComment };
