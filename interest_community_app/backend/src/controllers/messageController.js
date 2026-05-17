const pool = require('../config/database');

const sendMessage = async (req, res) => {
  try {
    const { receiver_id, content } = req.body;
    
    const result = await pool.query(
      'INSERT INTO messages (sender_id, receiver_id, content) VALUES ($1, $2, $3) RETURNING *',
      [req.user.id, receiver_id, content]
    );

    const messageWithUsers = await pool.query(
      'SELECT m.*, sender.username as sender_username, receiver.username as receiver_username FROM messages m JOIN users sender ON m.sender_id = sender.id JOIN users receiver ON m.receiver_id = receiver.id WHERE m.id = $1',
      [result.rows[0].id]
    );

    res.status(201).json(messageWithUsers.rows[0]);
  } catch (error) {
    console.error('Send message error:', error);
    res.status(500).json({ error: 'Server error' });
  }
};

const getConversations = async (req, res) => {
  try {
    const conversations = await pool.query(`
      WITH last_messages AS (
        SELECT DISTINCT ON (LEAST(sender_id, receiver_id), GREATEST(sender_id, receiver_id))
          m.*,
          LEAST(sender_id, receiver_id) as user1,
          GREATEST(sender_id, receiver_id) as user2
        FROM messages m
        WHERE m.sender_id = $1 OR m.receiver_id = $1
        ORDER BY LEAST(sender_id, receiver_id), GREATEST(sender_id, receiver_id), created_at DESC
      )
      SELECT lm.*, 
             CASE WHEN lm.sender_id = $1 THEN receiver.id ELSE sender.id END as other_user_id,
             CASE WHEN lm.sender_id = $1 THEN receiver.username ELSE sender.username END as other_username
      FROM last_messages lm
      JOIN users sender ON lm.sender_id = sender.id
      JOIN users receiver ON lm.receiver_id = receiver.id
      ORDER BY lm.created_at DESC
    `, [req.user.id]);

    res.json(conversations.rows);
  } catch (error) {
    console.error('Get conversations error:', error);
    res.status(500).json({ error: 'Server error' });
  }
};

const getMessages = async (req, res) => {
  try {
    const otherUserId = req.params.userId;
    
    const messages = await pool.query(
      'SELECT m.*, sender.username as sender_username, receiver.username as receiver_username FROM messages m JOIN users sender ON m.sender_id = sender.id JOIN users receiver ON m.receiver_id = receiver.id WHERE (m.sender_id = $1 AND m.receiver_id = $2) OR (m.sender_id = $2 AND m.receiver_id = $1) ORDER BY m.created_at ASC',
      [req.user.id, otherUserId]
    );

    res.json(messages.rows);
  } catch (error) {
    console.error('Get messages error:', error);
    res.status(500).json({ error: 'Server error' });
  }
};

module.exports = { sendMessage, getConversations, getMessages };
