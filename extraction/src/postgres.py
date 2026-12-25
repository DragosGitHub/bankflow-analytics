# pg8000 because Windows blocked the psycopg2 DLL
import ssl

import pg8000.dbapi
import pyarrow as pa


def connect(cfg, database):
    context = None
    if cfg.db_ssl in ("true", "require", "1"):
        context = ssl.create_default_context()

    conn = pg8000.dbapi.connect(
        host=cfg.db_host,
        port=cfg.db_port,
        user=cfg.db_user,
        password=cfg.db_password,
        database=database,
        ssl_context=context,
        timeout=60,
    )
    conn.autocommit = True
    # read everything in one snapshot so the tables match each other
    conn.cursor().execute("BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY")
    return conn


def table_schema(cur, table):
    # take types from the database, so an all-empty column does not change type
    cur.execute(
        """
        SELECT column_name, data_type, numeric_precision, numeric_scale
        FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = %s
        ORDER BY ordinal_position
        """,
        (table,),
    )
    col_names = cur.fetchall()
    if not col_names:
        raise ValueError(f"Table not found: {table}")

    type_map = {
        "smallint": pa.int16(),
        "integer": pa.int32(),
        "bigint": pa.int64(),
        "boolean": pa.bool_(),
        "text": pa.string(),
        "character": pa.string(),
        "character varying": pa.string(),
        "date": pa.date32(),
        "timestamp without time zone": pa.timestamp("us"),
    }

    fields = []
    for name, data_type, precision, scale in col_names:
        if data_type == "numeric" and precision is not None:
            arrow_type = pa.decimal128(precision, scale)
        elif data_type in type_map:
            arrow_type = type_map[data_type]
        else:
            raise ValueError(f"Unsupported type {data_type!r} for {table}.{name}")
        fields.append(pa.field(name, arrow_type))
    return pa.schema(fields)
