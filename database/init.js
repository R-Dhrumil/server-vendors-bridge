const fs = require('fs/promises');
const path = require('path');
const { Pool } = require('pg');
const env = require('../src/config/env');
const logger = require('../src/config/logger');

const schemaFiles = [
  'users.sql',
  'vendors.sql',
  'rfqs.sql',
  'quotations.sql',
  'platform.sql',
  'auth.sql',
  'ai_chat_history.sql',
  'add_vendor_user_id.sql',
];

const initializeDatabase = async () => {
  const pool = new Pool({
    connectionString: env.databaseUrl,
    max: 1,
    connectionTimeoutMillis: 10000,
  });
  let client;
  let transactionStarted = false;

  try {
    client = await pool.connect();
    await client.query('select 1');
    logger.info('Database connection established; initializing schema');

    await client.query('begin');
    transactionStarted = true;

    for (const fileName of schemaFiles) {
      const filePath = path.join(__dirname, fileName);
      const sql = await fs.readFile(filePath, 'utf8');
      await client.query(sql);
    }

    await client.query('grant all privileges on all tables in schema public to service_role');
    await client.query('commit');
    transactionStarted = false;
    logger.info('Database schema initialization completed');
  } catch (error) {
    if (client && transactionStarted) {
      try {
        await client.query('rollback');
      } catch (rollbackError) {
        logger.error('Database schema rollback failed', {
          message: rollbackError.message,
        });
      }
    }

    throw error;
  } finally {
    if (client) {
      client.release();
    }
    await pool.end();
  }
};

if (require.main === module) {
  initializeDatabase().catch((error) => {
    logger.error('Database schema initialization failed', {
      message: error.message,
      stack: error.stack,
    });
    process.exitCode = 1;
  });
}

module.exports = initializeDatabase;
