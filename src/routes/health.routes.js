const express = require('express');
const supabase = require('../config/db');
const logger = require('../config/logger');

const router = express.Router();

router.get('/', async (req, res) => {
  let databaseError;

  try {
    const { error } = await supabase
      .from('users')
      .select('id', { head: true })
      .limit(1);
    databaseError = error;
  } catch (error) {
    databaseError = error;
  }

  if (databaseError) {
    logger.error('Health check database query failed', {
      message: databaseError.message,
      code: databaseError.code,
    });

    return res.status(503).json({
      success: false,
      status: 'error',
      service: 'VendorBridge API',
      version: '1.0.0',
      checks: { database: 'error' },
      message: 'Service unavailable',
      timestamp: new Date().toISOString(),
    });
  }

  res.json({
    success: true,
    status: 'ok',
    service: 'VendorBridge API',
    version: '1.0.0',
    checks: { database: 'ok' },
    message: 'Service healthy',
    timestamp: new Date().toISOString(),
  });
});

module.exports = router;