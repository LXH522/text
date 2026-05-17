const pool = require('../config/database');

const getProfile = async (req, res) => {
  try {
    const user = await pool.query(
      'SELECT id, username, email, bio, avatar_url, created_at FROM users WHERE id = $1',
      [req.user.id]
    );

    if (user.rows.length === 0) {
      return res.status(404).json({ error: 'User not found' });
    }

    const interests = await pool.query(
      'SELECT t.name FROM user_interests ui JOIN tags t ON ui.tag_id = t.id WHERE ui.user_id = $1',
      [req.user.id]
    );

    res.json({
      ...user.rows[0],
      interests: interests.rows.map(i => i.name)
    });
  } catch (error) {
    console.error('Get profile error:', error);
    res.status(500).json({ error: 'Server error' });
  }
};

const updateProfile = async (req, res) => {
  try {
    const { username, bio, avatar_url } = req.body;
    
    const result = await pool.query(
      'UPDATE users SET username = COALESCE($1, username), bio = COALESCE($2, bio), avatar_url = COALESCE($3, avatar_url) WHERE id = $4 RETURNING id, username, email, bio, avatar_url',
      [username, bio, avatar_url, req.user.id]
    );

    res.json(result.rows[0]);
  } catch (error) {
    console.error('Update profile error:', error);
    res.status(500).json({ error: 'Server error' });
  }
};

const updateInterests = async (req, res) => {
  try {
    const { interests } = req.body;
    
    await pool.query('DELETE FROM user_interests WHERE user_id = $1', [req.user.id]);

    for (const interestName of interests) {
      let tag = await pool.query('SELECT id FROM tags WHERE name = $1', [interestName]);
      
      if (tag.rows.length === 0) {
        tag = await pool.query('INSERT INTO tags (name) VALUES ($1) RETURNING id', [interestName]);
      }

      await pool.query(
        'INSERT INTO user_interests (user_id, tag_id) VALUES ($1, $2)',
        [req.user.id, tag.rows[0].id]
      );
    }

    res.json({ message: 'Interests updated successfully', interests });
  } catch (error) {
    console.error('Update interests error:', error);
    res.status(500).json({ error: 'Server error' });
  }
};

const getUserById = async (req, res) => {
  try {
    const user = await pool.query(
      'SELECT id, username, email, bio, avatar_url, created_at FROM users WHERE id = $1',
      [req.params.id]
    );

    if (user.rows.length === 0) {
      return res.status(404).json({ error: 'User not found' });
    }

    const interests = await pool.query(
      'SELECT t.name FROM user_interests ui JOIN tags t ON ui.tag_id = t.id WHERE ui.user_id = $1',
      [req.params.id]
    );

    res.json({
      ...user.rows[0],
      interests: interests.rows.map(i => i.name)
    });
  } catch (error) {
    console.error('Get user error:', error);
    res.status(500).json({ error: 'Server error' });
  }
};

const getAllUsers = async (req, res) => {
  try {
    const users = await pool.query(
      'SELECT id, username, email, bio, avatar_url, created_at FROM users'
    );
    res.json(users.rows);
  } catch (error) {
    console.error('Get all users error:', error);
    res.status(500).json({ error: 'Server error' });
  }
};

module.exports = { getProfile, updateProfile, updateInterests, getUserById, getAllUsers };
