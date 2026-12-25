const fs = require('fs');
const path = require('path');
const readline = require('readline');
const { Client } = require('pg');

const root = path.join(__dirname, '..');
require('dotenv').config({ path: path.join(root, '.env') });

// core bank goes first, the two apps use its customer and account ids
const databases = ['banking_cbs', 'internet_banking', 'mobile_banking'];
const buildFiles = ['02_create_tables.sql', '03_insert_sample_data.sql'];
const checkFile = '04_validation_queries.sql';

function openDb(name) {
  const { DB_HOST, DB_PORT, DB_USER, DB_PASSWORD, DB_SSL } = process.env;
  if (!DB_HOST || !DB_USER) {
    throw new Error('Set DB_HOST and DB_USER in .env (copy .env.example)');
  }
  const client = new Client({
    host: DB_HOST,
    port: Number(DB_PORT || 5432),
    user: DB_USER,
    password: DB_PASSWORD || undefined,
    ssl: DB_SSL === 'true',
    database: name,
  });
  return client.connect().then(() => client);
}

async function withDb(name, work) {
  const client = await openDb(name);
  try {
    return await work(client);
  } finally {
    await client.end();
  }
}

// the whole file is sent at once, splitting on ";" would break the functions inside
function runFile(client, name, file) {
  const sql = fs.readFileSync(path.join(root, 'database', name, file), 'utf8');
  return client.query(sql).catch((err) => {
    throw new Error(`${name}/${file}: ${err.message}`);
  });
}

// every check query returns a "result" column with PASS or FAIL
async function runChecks(client, name) {
  const output = await runFile(client, name, checkFile);
  const rows = [].concat(output).flatMap((part) => part.rows).filter((row) => row.result);
  const failed = rows.filter((row) => row.result !== 'PASS');

  failed.forEach((row) => console.log('  failed:', row.check_name || JSON.stringify(row)));
  console.log(`${name}: ${rows.length - failed.length}/${rows.length} checks passed`);
  if (failed.length || !rows.length) {
    throw new Error(`data checks failed for ${name}`);
  }
  return rows.length;
}

async function createDatabase(name) {
  await withDb('postgres', async (client) => {
    const found = await client.query('SELECT 1 FROM pg_database WHERE datname = $1', [name]);
    if (!found.rowCount) {
      await client.query(`CREATE DATABASE ${name}`);
      console.log(`created ${name}`);
    }
  });
}

async function dropDatabases() {
  await withDb('postgres', async (client) => {
    for (const name of [...databases].reverse()) {
      // open connections (DBeaver etc) would block the drop
      await client.query(
        'SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE datname = $1',
        [name]
      );
      await client.query(`DROP DATABASE IF EXISTS ${name}`);
      console.log(`dropped ${name}`);
    }
  });
}

function ask(question) {
  const prompt = readline.createInterface({ input: process.stdin, output: process.stdout });
  return new Promise((resolve) => {
    prompt.question(question, (answer) => {
      prompt.close();
      resolve(answer.trim().toLowerCase());
    });
  });
}

async function main() {
  const args = process.argv.slice(2);
  const checkOnly = args.includes('--validate-only');

  if (args.includes('--reset')) {
    if (!args.includes('--yes') && (await ask('This deletes all three databases. Type yes: ')) !== 'yes') {
      console.log('Nothing changed.');
      return;
    }
    await dropDatabases();
  }

  let total = 0;
  for (const name of databases) {
    if (!checkOnly) {
      await createDatabase(name);
    }
    await withDb(name, async (client) => {
      if (!checkOnly) {
        for (const file of buildFiles) {
          await runFile(client, name, file);
        }
      }
      total += await runChecks(client, name);
    });
  }
  console.log(`Done. ${total} checks passed.`);
}

main().catch((err) => {
  console.error('Error:', err.message);
  process.exit(1);
});
