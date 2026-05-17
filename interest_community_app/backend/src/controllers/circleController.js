const pool = require('../config/database');

const createCircle = async (req, res) => {
  try {
    const { name, description, category } = req.body;
    
    const result = await pool.query(
      'INSERT INTO circles (name, description, category, creator_id) VALUES ($1, $2, $3, $4) RETURNING *',
      [name, description, category, req.user.id]
    );

    await pool.query(
      'INSERT INTO circle_members (circle_id, user_id, role) VALUES ($1, $2, $3)',
      [result.rows[0].id, req.user.id, 'admin']
    );

    res.status(201).json(result.rows[0]);
  } catch (error) {
    console.error('Create circle error:', error);
    res.status(500).json({ error: 'Server error' });
  }
};

const getAllCircles = async (req, res) => {
  try {
    const circles = await pool.query(
      'SELECT c.*, COUNT(cm.user_id) as member_count FROM circles c LEFT JOIN circle_members cm ON c.id = cm.circle_id GROUP BY c.id ORDER BY created_at DESC'
    );
    res.json(circles.rows);
  } catch (error) {
    console.error('Get all circles error:', error);
    res.status(500).json({ error: 'Server error' });
  }
};

const getCircleById = async (req, res) => {
  try {
    const circle = await pool.query(
      'SELECT c.*, COUNT(cm.user_id) as member_count FROM circles c LEFT JOIN circle_members cm ON c.id = cm.circle_id WHERE c.id = $1 GROUP BY c.id',
      [req.params.id]
    );

    if (circle.rows.length === 0) {
      return res.status(404).json({ error: 'Circle not found' });
    }

    res.json(circle.rows[0]);
  } catch (error) {
    console.error('Get circle error:', error);
    res.status(500).json({ error: 'Server error' });
  }
};

const joinCircle = async (req, res) => {
  try {
    const circleId = req.params.id;

    const existing = await pool.query(
      'SELECT * FROM circle_members WHERE circle_id = $1 AND user_id = $2',
      [circleId, req.user.id]
    );

    if (existing.rows.length > 0) {
      return res.status(400).json({ error: 'Already a member' });
    }

    await pool.query(
      'INSERT INTO circle_members (circle_id, user_id, role) VALUES ($1, $2, $3)',
      [circleId, req.user.id, 'member']
    );

    res.json({ message: 'Joined circle successfully' });
  } catch (error) {
    console.error('Join circle error:', error);
    res.status(500).json({ error: 'Server error' });
  }
};

const leaveCircle = async (req, res) => {
  try {
    await pool.query(
      'DELETE FROM circle_members WHERE circle_id = $1 AND user_id = $2',
      [req.params.id, req.user.id]
    );

    res.json({ message: 'Left circle successfully' });
  } catch (error) {
    console.error('Leave circle error:', error);
    res.status(500).json({ error: 'Server error' });
  }
};

const getCircleMembers = async (req, res) => {
  try {
    const members = await pool.query(
      'SELECT u.id, u.username, u.email, u.avatar_url, cm.role FROM circle_members cm JOIN users u ON cm.user_id = u.id WHERE cm.circle_id = $1',
      [req.params.id]
    );

    res.json(members.rows);
  } catch (error) {
    console.error('Get circle members error:', error);
    res.status(500).json({ error: 'Server error' });
  }
};

module.exports = { createCircle, getAllCircles, getCircleById, joinCircle, leaveCircle, getCircleMembers };
