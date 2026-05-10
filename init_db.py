import sqlite3


CREATE_TABLE_QUERY = """
CREATE TABLE IF NOT EXISTS Credentials (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    ssid TEXT NOT NULL,
    password TEXT NOT NULL
);
"""

INSERT_QUERY = "INSERT INTO Credentials (ssid, password) VALUES (?, ?)"

def init_db():
    with sqlite3.connect('credentials.db') as connection:
        cursor = connection.cursor()
        cursor.execute(CREATE_TABLE_QUERY)
        connection.commit()