
import duckdb
import pathlib

con = duckdb.connect('fraud.duckdb')

for f in sorted(pathlib.Path('sql').glob('0*.sql')):
    for stmt in f.read_text().split(';'):
        if stmt.strip():
            con.execute(stmt)
    print('ran', f.name)

con.close()
