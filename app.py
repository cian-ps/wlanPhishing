from flask import Flask, render_template, request
import sqlite3
import os
from dotenv import load_dotenv


load_dotenv()

SSID = os.getenv('SSID')

create_table_query = """
CREATE TABLE IF NOT EXISTS Credentials (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    username TEXT NOT NULL,
    password TEXT NOT NULL
);
"""

insert_query = "INSERT INTO Credentials (username, password) VALUES (?, ?)"

with sqlite3.connect('credentials.db') as connection:
    cursor = connection.cursor()
    cursor.execute(create_table_query)
    connection.commit()

def print_info(msg):
    print(f"[INFO] \033[91m{msg}\033[0m")


app = Flask(__name__)

@app.route('/', methods=['GET', 'POST'])
def index():
    if request.method == 'POST':
        password1 = request.form['password']
        password2 = request.form['repeat_password']
        if password1 == password2:
            with sqlite3.connect('credentials.db') as connection:
                cursor = connection.cursor()
                cursor.execute(insert_query, (password1, password2))
                connection.commit()
            print_info("Received Password")
            return render_template('index.html', ssid=SSID, valid_form=True)
        else:
            return render_template('index.html', ssid=SSID, valid_form=False, error='Passwords must match')
    return render_template('index.html', ssid=SSID)

if __name__ == '__main__':
    app.run()