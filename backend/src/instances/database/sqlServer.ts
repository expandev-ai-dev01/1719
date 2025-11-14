import sql, { ConnectionPool, IRecordSet, Request } from 'mssql';
import { config } from '@/config/config';

let pool: ConnectionPool;

const dbConfig = {
  server: config.database.server,
  port: config.database.port,
  user: config.database.user,
  password: config.database.password,
  database: config.database.database,
  options: config.database.options,
  pool: config.database.pool,
};

async function getPool(): Promise<ConnectionPool> {
  if (pool && pool.connected) {
    return pool;
  }
  try {
    pool = await new ConnectionPool(dbConfig).connect();
    console.log('Database connection pool created successfully.');

    pool.on('error', (err) => {
      console.error('Database Pool Error:', err);
      // Consider implementing a reconnection strategy or graceful shutdown
    });

    return pool;
  } catch (err) {
    console.error('Failed to create database connection pool:', err);
    process.exit(1); // Exit if cannot connect to DB on startup
  }
}

export enum ExpectedReturn {
  Single,
  Multi,
  None,
}

/**
 * @summary Executes a stored procedure against the database.
 * @param routine The name of the stored procedure to execute (e.g., '[schema].[spName]').
 * @param parameters An object containing the parameters for the stored procedure.
 * @param expectedReturn Specifies the expected return type (Single, Multi, None).
 * @param transaction An optional transaction object to run the query within.
 * @param resultSetNames An optional array of names for multiple result sets.
 * @returns The result of the database operation based on expectedReturn.
 */
export async function dbRequest(
  routine: string,
  parameters: object,
  expectedReturn: ExpectedReturn,
  transaction?: sql.Transaction,
  resultSetNames?: string[]
): Promise<any> {
  const pool = await getPool();
  const request = transaction ? transaction.request() : pool.request();

  for (const key in parameters) {
    if (Object.prototype.hasOwnProperty.call(parameters, key)) {
      request.input(key, (parameters as any)[key]);
    }
  }

  const result = await request.execute(routine);

  switch (expectedReturn) {
    case ExpectedReturn.Single:
      return result.recordset[0] || null;

    case ExpectedReturn.Multi:
      if (resultSetNames && resultSetNames.length > 0) {
        const namedResultSets: { [key: string]: IRecordSet<any> } = {};
        result.recordsets.forEach((rs, index) => {
          const name = resultSetNames[index] || `resultSet${index}`;
          namedResultSets[name] = rs;
        });
        return namedResultSets;
      }
      return result.recordsets;

    case ExpectedReturn.None:
    default:
      return;
  }
}

export { getPool };
