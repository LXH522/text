const { validationResult } = require('express-validator');

const validate = (req, res, next) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    return res.status(400).json({ errors: errors.array() });
  }
  next();
};

const validateRegister = [
  require('express-validator').body('username')
    .isLength({ min: 3 })
    .withMessage('Username must be at least 3 characters'),
  require('express-validator').body('email')
    .isEmail()
    .withMessage('Please enter a valid email'),
  require('express-validator').body('password')
    .isLength({ min: 6 })
    .withMessage('Password must be at least 6 characters'),
  validate
];

const validateLogin = [
  require('express-validator').body('email')
    .isEmail()
    .withMessage('Please enter a valid email'),
  require('express-validator').body('password')
    .notEmpty()
    .withMessage('Password is required'),
  validate
];

module.exports = { validateRegister, validateLogin };
