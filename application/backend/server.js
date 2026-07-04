const express = require('express');
const cors = require('cors');
const oracledb = require('oracledb');
require('dotenv').config();

const app = express();
const PORT = Number(process.env.PORT || 5000);
const TABLE_ORDER = [
  'depot',
  'carrier',
  'client',
  'route',
  'vehicle',
  'driver',
  'shipment',
  'domestic_shipment',
  'international_shipment',
  'individual_client',
  'corporate_client',
  'truck',
  'van',
  'full_time_driver',
  'contract_driver',
  'domestic_route',
  'international_route',
  'driver_vehicle',
  'log',
  'tracking_update',
  'invoice',
];
const TABLE_GROUP = {
  depot: 'Core',
  carrier: 'Core',
  client: 'Core',
  route: 'Core',
  vehicle: 'Core',
  driver: 'Core',
  shipment: 'Core',
  domestic_shipment: 'Subtypes',
  international_shipment: 'Subtypes',
  individual_client: 'Subtypes',
  corporate_client: 'Subtypes',
  truck: 'Subtypes',
  van: 'Subtypes',
  full_time_driver: 'Subtypes',
  contract_driver: 'Subtypes',
  domestic_route: 'Subtypes',
  international_route: 'Subtypes',
  driver_vehicle: 'Operations',
  log: 'Operations',
  tracking_update: 'Operations',
  invoice: 'Operations',
};
const TABLE_DESCRIPTIONS = {
  depot: 'Regional shipment depots where orders are processed.',
  carrier: 'Transport companies that own vehicles and employ drivers.',
  client: 'Master customer records for individual and corporate clients.',
  route: 'Reusable route definitions with origin, destination, and distance.',
  vehicle: 'Fleet records for trucks and vans.',
  driver: 'Driver master data linked to carriers.',
  shipment: 'Core transaction table connecting depot, client, vehicle, and route.',
  domestic_shipment: 'Subtype table for local shipments with domestic fees.',
  international_shipment: 'Subtype table for cross-border shipments.',
  individual_client: 'Subtype table for personal customers.',
  corporate_client: 'Subtype table for registered companies.',
  truck: 'Subtype table for truck-specific payload attributes.',
  van: 'Subtype table for van-specific volume attributes.',
  full_time_driver: 'Subtype table for salaried employees.',
  contract_driver: 'Subtype table for outsourced drivers.',
  domestic_route: 'Subtype table for local route attributes.',
  international_route: 'Subtype table for international route attributes.',
  driver_vehicle: 'Associative table for driver-to-vehicle assignments.',
  log: 'Operational activity log for shipments and automation events.',
  tracking_update: 'Timeline of shipment location and status updates.',
  invoice: 'One invoice per shipment with payment tracking.',
};
const ENUM_VALUES = {
  vehicle: { veh_type: ['Truck', 'Van'] },
  shipment: { status: ['Pending', 'In Transit', 'Delivered', 'Cancelled'] },
  tracking_update: { status: ['Pending', 'In Transit', 'Delivered', 'Cancelled'] },
  invoice: { payment_status: ['Unpaid', 'Paid', 'Partial'] },
};
const GENERATED_PRIMARY_KEYS = {
  depot: 'depot_id',
  carrier: 'carrier_id',
  client: 'client_id',
  route: 'route_id',
  vehicle: 'vehicle_id',
  driver: 'driver_id',
  shipment: 'shipment_id',
  log: 'log_id',
  tracking_update: 'tracking_id',
  invoice: 'invoice_id',
};
const TEXTAREA_COLUMNS = new Set([
  'address',
  'description',
  'customs_info',
  'transit_countries',
]);
const DATE_COLUMNS = new Set(['shipment_date', 'log_date', 'issue_date']);
const DATETIME_COLUMNS = new Set(['update_time']);
const ALLOWED_TABLES = new Set(TABLE_ORDER);
const metadataCache = new Map();
const useThickMode = String(process.env.USE_THICK_MODE || 'true').toLowerCase() !== 'false';
let thickModeEnabled = false;
let thickModeError = null;
let poolPromise = null;

app.use(cors());
app.use(express.json({ limit: '2mb' }));

oracledb.outFormat = oracledb.OUT_FORMAT_OBJECT;
oracledb.autoCommit = true;

if (useThickMode) {
  try {
    if (process.env.ORACLE_CLIENT_LIB_DIR) {
      oracledb.initOracleClient({ libDir: process.env.ORACLE_CLIENT_LIB_DIR });
    } else {
      oracledb.initOracleClient();
    }
    thickModeEnabled = true;
  } catch (error) {
    thickModeError = error;
  }
}

function quoteIdentifier(identifier) {
  if (!/^[A-Za-z_][A-Za-z0-9_]*$/.test(identifier)) {
    throw new Error(`Invalid identifier: ${identifier}`);
  }
  return identifier.toUpperCase();
}

function humanize(value) {
  return value
    .split('_')
    .map((part) => part.charAt(0).toUpperCase() + part.slice(1))
    .join(' ');
}

function assertAllowedTable(tableName) {
  if (!ALLOWED_TABLES.has(tableName)) {
    const error = new Error(`Table "${tableName}" is not part of this project.`);
    error.status = 404;
    throw error;
  }
}

function makeHttpError(message, status = 400) {
  const error = new Error(message);
  error.status = status;
  return error;
}

function getUiType(column) {
  if (DATETIME_COLUMNS.has(column.name)) {
    return 'datetime';
  }
  if (DATE_COLUMNS.has(column.name)) {
    return 'date';
  }
  if (TEXTAREA_COLUMNS.has(column.name)) {
    return 'textarea';
  }
  if (['number', 'float', 'binary_float', 'binary_double'].includes(column.dataType)) {
    return 'number';
  }
  return 'text';
}

function isNumericColumn(column) {
  return ['number', 'float', 'binary_float', 'binary_double'].includes(column.dataType);
}

function normalizePayload(payload) {
  if (!payload || typeof payload !== 'object' || Array.isArray(payload)) {
    throw makeHttpError('Request body must be a JSON object.', 400);
  }
  return payload;
}

function normalizeStringValue(rawValue) {
  if (rawValue === null || rawValue === undefined) {
    return null;
  }
  if (typeof rawValue !== 'string') {
    return String(rawValue);
  }
  const trimmed = rawValue.trim();
  return trimmed === '' ? null : trimmed;
}

function prepareColumnValue(column, rawValue) {
  if (rawValue === undefined) {
    return { skip: true };
  }

  if (rawValue === null) {
    return { value: null, expression: null };
  }

  if (column.uiType === 'number') {
    const value = typeof rawValue === 'number' ? rawValue : Number(String(rawValue).trim());
    if (Number.isNaN(value)) {
      throw makeHttpError(`Column ${column.name} requires a numeric value.`, 400);
    }
    return { value, expression: null };
  }

  if (column.uiType === 'date') {
    const value = normalizeStringValue(rawValue);
    return {
      value,
      expression: value === null ? null : `TO_DATE(:${column.name}, 'YYYY-MM-DD')`,
    };
  }

  if (column.uiType === 'datetime') {
    let value = normalizeStringValue(rawValue);
    if (value && value.includes('T')) {
      value = `${value.replace('T', ' ')}:00`;
    }
    return {
      value,
      expression: value === null ? null : `TO_DATE(:${column.name}, 'YYYY-MM-DD HH24:MI:SS')`,
    };
  }

  return { value: normalizeStringValue(rawValue), expression: null };
}

function getDisplayExpression(column) {
  const columnSql = quoteIdentifier(column.name);
  if (column.uiType === 'date') {
    return `TO_CHAR(${columnSql}, 'YYYY-MM-DD') AS "${column.name}"`;
  }
  if (column.uiType === 'datetime') {
    return `TO_CHAR(${columnSql}, 'YYYY-MM-DD HH24:MI:SS') AS "${column.name}"`;
  }
  return `${columnSql} AS "${column.name}"`;
}

function getSearchExpression(column) {
  const columnSql = quoteIdentifier(column.name);
  if (column.uiType === 'date') {
    return `LOWER(NVL(TO_CHAR(${columnSql}, 'YYYY-MM-DD'), ''))`;
  }
  if (column.uiType === 'datetime') {
    return `LOWER(NVL(TO_CHAR(${columnSql}, 'YYYY-MM-DD HH24:MI:SS'), ''))`;
  }
  return `LOWER(NVL(TO_CHAR(${columnSql}), ''))`;
}

function buildReferenceLabel(row, primaryKey, labelColumns) {
  const parts = [row[primaryKey]];
  for (const columnName of labelColumns) {
    const value = row[columnName];
    if (value !== null && value !== undefined && value !== '') {
      parts.push(value);
    }
  }
  return parts.join(' - ');
}

function pickLabelColumns(columns) {
  return columns
    .filter((column) => !column.isPrimary && !column.foreignKey && !['number'].includes(column.uiType))
    .map((column) => column.name)
    .filter((columnName) => !columnName.endsWith('_date'))
    .slice(0, 2);
}

function formatOracleError(error) {
  if (!error) {
    return 'Unknown database error.';
  }

  const rawMessage = String(error.message || '').split('\n')[0].replace(/^ORA-\d+:\s*/, '').trim();

  switch (error.errorNum) {
    case 1:
      return 'Duplicate value violates a UNIQUE constraint.';
    case 1400:
      return 'A required field is missing.';
    case 1722:
      return 'A numeric field contains invalid text.';
    case 1841:
    case 1843:
    case 1861:
      return 'Date or time format is invalid.';
    case 2291:
      return 'A referenced parent record does not exist.';
    case 2292:
      return 'This record cannot be removed because dependent child records still exist.';
    case 12899:
      return 'One of the entered text values is too long for its database column.';
    default:
      if (error.errorNum >= 20000 && error.errorNum < 21000 && rawMessage) {
        return rawMessage;
      }
      return rawMessage || 'Database request failed.';
  }
}

async function getPool() {
  if (!poolPromise) {
    if (useThickMode && !thickModeEnabled) {
      const baseMessage = 'Oracle Client libraries could not be loaded. Oracle 11g XE requires node-oracledb Thick mode.';
      const detail = thickModeError ? ` ${thickModeError.message}` : '';
      throw makeHttpError(baseMessage + detail, 500);
    }

    poolPromise = oracledb.createPool({
      user: process.env.DB_USER || 'system',
      password: process.env.DB_PASSWORD || 'oracle',
      connectString: process.env.DB_CONNECT_STRING || '127.0.0.1/XE',
      poolMin: 1,
      poolMax: Number(process.env.DB_POOL_MAX || 8),
      poolIncrement: 1,
      poolTimeout: 60,
    });
  }
  return poolPromise;
}

async function withConnection(callback) {
  const pool = await getPool();
  const connection = await pool.getConnection();
  try {
    return await callback(connection);
  } finally {
    await connection.close();
  }
}

async function getTableMetadata(tableName) {
  assertAllowedTable(tableName);
  if (metadataCache.has(tableName)) {
    return metadataCache.get(tableName);
  }

  const metadata = await withConnection(async (connection) => {
    const table = quoteIdentifier(tableName);

    const columnResult = await connection.execute(
      `
        SELECT column_name, data_type, data_length, data_precision, data_scale, nullable, data_default, column_id
        FROM user_tab_columns
        WHERE table_name = :table_name
        ORDER BY column_id
      `,
      { table_name: table },
    );

    if (columnResult.rows.length === 0) {
      throw makeHttpError(`Table "${tableName}" was not found in the connected schema.`, 404);
    }

    const pkResult = await connection.execute(
      `
        SELECT cols.column_name
        FROM user_constraints cons
        JOIN user_cons_columns cols
          ON cons.constraint_name = cols.constraint_name
        WHERE cons.table_name = :table_name
          AND cons.constraint_type = 'P'
        ORDER BY cols.position
      `,
      { table_name: table },
    );

    const fkResult = await connection.execute(
      `
        SELECT child_cols.column_name AS column_name,
               parent_cons.table_name AS referenced_table_name,
               parent_cols.column_name AS referenced_column_name
        FROM user_constraints child_cons
        JOIN user_cons_columns child_cols
          ON child_cons.constraint_name = child_cols.constraint_name
        JOIN user_constraints parent_cons
          ON child_cons.r_constraint_name = parent_cons.constraint_name
        JOIN user_cons_columns parent_cols
          ON parent_cons.constraint_name = parent_cols.constraint_name
         AND parent_cols.position = child_cols.position
        WHERE child_cons.table_name = :table_name
          AND child_cons.constraint_type = 'R'
        ORDER BY child_cols.position
      `,
      { table_name: table },
    );

    const primaryKeys = pkResult.rows.map((row) => row.COLUMN_NAME.toLowerCase());
    const pkSet = new Set(primaryKeys);
    const fkMap = new Map(
      fkResult.rows.map((row) => [
        row.COLUMN_NAME.toLowerCase(),
        {
          table: row.REFERENCED_TABLE_NAME.toLowerCase(),
          column: row.REFERENCED_COLUMN_NAME.toLowerCase(),
        },
      ]),
    );

    const columns = columnResult.rows.map((row) => {
      const name = row.COLUMN_NAME.toLowerCase();
      const dataType = String(row.DATA_TYPE || '').toLowerCase();
      const column = {
        name,
        dataType,
        length: row.DATA_LENGTH,
        precision: row.DATA_PRECISION,
        scale: row.DATA_SCALE,
        isNullable: row.NULLABLE === 'Y',
        isPrimary: pkSet.has(name),
        isGenerated: GENERATED_PRIMARY_KEYS[tableName] === name,
        defaultValue: row.DATA_DEFAULT ? String(row.DATA_DEFAULT).trim() : null,
        foreignKey: fkMap.get(name) || null,
        allowedValues: ENUM_VALUES[tableName]?.[name] || [],
      };
      column.uiType = getUiType(column);
      return column;
    });

    const referenceOptions = {};
    for (const column of columns) {
      if (column.foreignKey) {
        referenceOptions[column.name] = await getReferenceOptions(column.foreignKey.table);
      }
    }

    return {
      table: tableName,
      label: humanize(tableName),
      description: TABLE_DESCRIPTIONS[tableName] || 'Project table',
      group: TABLE_GROUP[tableName] || 'Other',
      columns,
      primaryKeys,
      referenceOptions,
    };
  });

  metadataCache.set(tableName, metadata);
  return metadata;
}

async function getReferenceOptions(tableName) {
  const metadata = metadataCache.get(tableName) || (await getTableMetadata(tableName));
  const primaryKey = metadata.primaryKeys[0];
  if (!primaryKey) {
    return [];
  }

  const labelColumns = pickLabelColumns(metadata.columns);
  const selectColumns = metadata.columns.map((column) => getDisplayExpression(column)).join(', ');
  const orderClause = metadata.primaryKeys.length > 0
    ? metadata.primaryKeys.map((key) => quoteIdentifier(key)).join(', ')
    : quoteIdentifier(metadata.columns[0].name);

  return withConnection(async (connection) => {
    const result = await connection.execute(
      `
        SELECT *
        FROM (
          SELECT ${selectColumns}
          FROM ${quoteIdentifier(tableName)}
          ORDER BY ${orderClause}
        )
        WHERE ROWNUM <= 200
      `,
    );

    return result.rows.map((row) => ({
      value: row[primaryKey],
      label: buildReferenceLabel(row, primaryKey, labelColumns),
    }));
  });
}

function buildWhereClauseFromKeys(primaryKeys, keysPayload, bindPrefix = 'pk_') {
  const bindValues = {};
  const clauses = [];

  for (const primaryKey of primaryKeys) {
    const rawValue = keysPayload?.[primaryKey];
    if (rawValue === undefined || rawValue === null || rawValue === '') {
      throw makeHttpError(`Primary key ${primaryKey} is required for this operation.`, 400);
    }
    const bindName = `${bindPrefix}${primaryKey}`;
    bindValues[bindName] = rawValue;
    clauses.push(`${quoteIdentifier(primaryKey)} = :${bindName}`);
  }

  return { clause: clauses.join(' AND '), bindValues };
}

async function getTableRows(tableName, searchText, limit = 200) {
  const metadata = await getTableMetadata(tableName);
  const selectClause = metadata.columns.map((column) => getDisplayExpression(column)).join(', ');
  const orderClause = metadata.primaryKeys.length > 0
    ? metadata.primaryKeys.map((key) => quoteIdentifier(key)).join(', ')
    : quoteIdentifier(metadata.columns[0].name);

  let sql = `SELECT * FROM (SELECT ${selectClause} FROM ${quoteIdentifier(tableName)}`;
  const binds = { row_limit: limit };

  if (searchText && searchText.trim()) {
    const searchConditions = metadata.columns.map((column) => `${getSearchExpression(column)} LIKE :search_text`);
    sql += ` WHERE ${searchConditions.join(' OR ')}`;
    binds.search_text = `%${searchText.trim().toLowerCase()}%`;
  }

  sql += ` ORDER BY ${orderClause}) WHERE ROWNUM <= :row_limit`;

  return withConnection(async (connection) => {
    const result = await connection.execute(sql, binds);
    return result.rows;
  });
}

async function insertRow(tableName, payload) {
  const metadata = await getTableMetadata(tableName);
  const body = normalizePayload(payload);
  const columns = [];
  const expressions = [];
  const binds = {};

  for (const column of metadata.columns) {
    if (column.isGenerated && (body[column.name] === undefined || body[column.name] === null || body[column.name] === '')) {
      continue;
    }

    const prepared = prepareColumnValue(column, body[column.name]);
    if (prepared.skip) {
      continue;
    }

    columns.push(quoteIdentifier(column.name));
    expressions.push(prepared.expression || `:${column.name}`);
    binds[column.name] = prepared.value;
  }

  if (columns.length === 0) {
    throw makeHttpError('No values were provided for insertion.', 400);
  }

  return withConnection(async (connection) => {
    await connection.execute(
      `INSERT INTO ${quoteIdentifier(tableName)} (${columns.join(', ')}) VALUES (${expressions.join(', ')})`,
      binds,
    );
  });
}

async function updateRow(tableName, keysPayload, payload) {
  const metadata = await getTableMetadata(tableName);
  const body = normalizePayload(payload);
  const setClauses = [];
  const binds = {};

  for (const column of metadata.columns) {
    if (column.isPrimary) {
      continue;
    }

    const prepared = prepareColumnValue(column, body[column.name]);
    if (prepared.skip) {
      continue;
    }

    setClauses.push(`${quoteIdentifier(column.name)} = ${prepared.expression || `:${column.name}`}`);
    binds[column.name] = prepared.value;
  }

  if (setClauses.length === 0) {
    throw makeHttpError('This table has no editable non-key columns. Use create/delete for assignment-style tables.', 400);
  }

  const keyFilter = buildWhereClauseFromKeys(metadata.primaryKeys, keysPayload);
  Object.assign(binds, keyFilter.bindValues);

  return withConnection(async (connection) => {
    const result = await connection.execute(
      `UPDATE ${quoteIdentifier(tableName)} SET ${setClauses.join(', ')} WHERE ${keyFilter.clause}`,
      binds,
    );
    if (result.rowsAffected === 0) {
      throw makeHttpError('No matching record was found to update.', 404);
    }
  });
}

async function deleteRow(tableName, keysPayload) {
  const metadata = await getTableMetadata(tableName);
  const keyFilter = buildWhereClauseFromKeys(metadata.primaryKeys, keysPayload);

  return withConnection(async (connection) => {
    const result = await connection.execute(
      `DELETE FROM ${quoteIdentifier(tableName)} WHERE ${keyFilter.clause}`,
      keyFilter.bindValues,
    );
    if (result.rowsAffected === 0) {
      throw makeHttpError('No matching record was found to delete.', 404);
    }
  });
}

function asyncRoute(handler) {
  return async (req, res) => {
    try {
      await handler(req, res);
    } catch (error) {
      console.error(error);
      res.status(error.status || 500).json({
        message: error.status ? error.message : formatOracleError(error),
      });
    }
  };
}

app.get('/api/health', asyncRoute(async (_req, res) => {
  let dbStatus = 'disconnected';
  let currentUser = null;
  let tableCount = null;

  try {
    const info = await withConnection(async (connection) => {
      const userResult = await connection.execute('SELECT USER AS current_user FROM dual');
      const countResult = await connection.execute('SELECT COUNT(*) AS table_count FROM user_tables');
      return {
        currentUser: userResult.rows[0].CURRENT_USER,
        tableCount: countResult.rows[0].TABLE_COUNT,
      };
    });
    dbStatus = 'connected';
    currentUser = info.currentUser;
    tableCount = info.tableCount;
  } catch (error) {
    dbStatus = 'error';
  }

  res.json({
    status: 'ok',
    dbStatus,
    currentUser,
    tableCount,
    thickModeRequired: useThickMode,
    thickModeEnabled,
    thickModeMessage: thickModeError ? thickModeError.message : 'Thick mode ready.',
    oracleTarget: 'Oracle 11g XE',
  });
}));

app.get('/api/tables', asyncRoute(async (_req, res) => {
  res.json({
    tables: TABLE_ORDER.map((tableName) => ({
      name: tableName,
      label: humanize(tableName),
      description: TABLE_DESCRIPTIONS[tableName] || 'Project table',
      group: TABLE_GROUP[tableName] || 'Other',
    })),
  });
}));

app.get('/api/tables/:table/meta', asyncRoute(async (req, res) => {
  const metadata = await getTableMetadata(req.params.table);
  res.json(metadata);
}));

app.get('/api/tables/:table/rows', asyncRoute(async (req, res) => {
  assertAllowedTable(req.params.table);
  const limit = Math.max(1, Math.min(Number(req.query.limit || 200), 500));
  const rows = await getTableRows(req.params.table, String(req.query.search || ''), limit);
  res.json({ rows });
}));

app.post('/api/tables/:table/rows', asyncRoute(async (req, res) => {
  assertAllowedTable(req.params.table);
  await insertRow(req.params.table, req.body || {});
  res.status(201).json({ message: 'Record created successfully.' });
}));

app.put('/api/tables/:table/rows', asyncRoute(async (req, res) => {
  assertAllowedTable(req.params.table);
  await updateRow(req.params.table, req.body?.keys || {}, req.body?.data || {});
  res.json({ message: 'Record updated successfully.' });
}));

app.delete('/api/tables/:table/rows', asyncRoute(async (req, res) => {
  assertAllowedTable(req.params.table);
  await deleteRow(req.params.table, req.body?.keys || {});
  res.json({ message: 'Record deleted successfully.' });
}));

app.use((_req, res) => {
  res.status(404).json({ message: 'Endpoint not found.' });
});

app.listen(PORT, () => {
  console.log(`Supply Chain Oracle backend running on http://localhost:${PORT}`);
  if (useThickMode && !thickModeEnabled && thickModeError) {
    console.warn('Oracle Thick mode initialization warning:', thickModeError.message);
  }
});
