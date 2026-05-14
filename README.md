# wlanPhishing - Phish WiFi Passwords

---

>Evil Twin Attack Template

>Launches a rogue access point and a captive portal that displays a fake *TP-Link Firmware Upgrade* message and prompts the user to enter their WiFi password. The password it then sent to the attacker and stored in a SQLite database.

### 🚨 DISCLAIMER 🚨

**Designed for educational purposes only. Use this software exclusively on networks you own or have permission to attack.**

## Demo

---

<p align="center">
    <img src="assets/demo.gif" alt="demo"/>
</p>

## 🚀 Quick Start

---

1. Create a virtual environment and intall dependencies

```bash
python3 -m venv .venv
source venv/bin/activate
pip install -r requirements.txt
```

*Optional*: You can run the `app.py` file directly, to test the phishing page just on your local machine first:

```bash
python app.py
```

2. Set environment variables

```bash
cp .env.example .env
```

Change two variables in the `.env` file:
- `INTERFACE` - The name of wireless interface used to launch the AP (e.g. `wlan0`)
- `SSID` - The SSID of the rogue access point

3. Run the script

```bash
sudo ./run.sh
```

## Configuration

---

Configuration is done through environment variables in the `.env` file.

```bash
cp .env.example .env
```

| Variable | Description | Default |
|----------|-------------|---------|
| `INTERFACE` | The name of your wireless interface used to launch the AP | `None` |
| `SSID` | The name of the WiFi network | `None` |
| `GATEWAY` | Gateway IP address | `192.168.1.1` |
| `NET` | The beginning of the private IP address range | `192.168.1.0` |
| `DHCP_RANGE` | DHCP Range; format: `start,end,netmask,lease_time` | `192.168.1.2,192.168.1.30,255.255.255.0,12h` |
| `DRIVER` | Hostapd driver; the default `nl80211` is compatible with all Linux mac80211 drivers | `nl80211` |
| `HW_MODE` | Hardware mode; the default `g` is for 2.4GHz | `g` |
| `CHANNEL` | The WiFi channel | `8` |
| `FLASK_APP` | The application to run | `app.py` |
| `FLASK_ENV` | Development or production environment | `production` |
| `FLASK_RUN_HOST` | The host IP address to run the application on | `0.0.0.0` |
| `FLASK_RUN_PORT` | The port to run the application on | `8080` |

## 🔍 How it works

---

The `run.sh` script uses the following tools to launch the AP:
- `hostapd` - A user space tool enabling a network interface card to act as an access point
- `dnsmasq` - A lightweight DNS and DHCP server
- `nginx` - A web server used as a reverse proxy to the phishing page
- `Flask` - A micro web framework for Python used to serve the phishing page

Hostapd, dnsmasq and nginx will be installed automatically if they are not already installed on your system.

**Nginx's currently enabled sites, if any, will be replaced with the phishing page.**

Python dependencies need to be installed manually through the `requirements.txt` file. Make sure to create a virtual environment within the `.venv/` directory.

When running the script, the Flask application will be run on all available network interfaces. Once the user enters a password, it will be stored in the `credentials.db` file
which contains the SQLite database.

To query the database you can run:

```bash
sqlite3 credentials.db
sqlite> SELECT * FROM Credentials;
```

The attack will stop itself when the user completes the fake upgrade process. Otherwise, you can always manually stop the attack with `Ctrl+C`. All background processes will be terminated automatically.

### Wireless Interfaces

When using a WiFi adapter make sure that the adapter supports access point mode and that proper drivers are installed. [ALFA Network adapters](https://docs.alfa.com.tw/), which is what I'm using, are known to work well with Kali Linux and Debian-based systems.

You can also run hostapd on a supported internal network interface card (NIC). Again you'll need to check for AP mode support and proper drivers. Running hostapd on your internal NIC will however disconnect your computer from the internet, unless you properly configure hostapd for routing.

## Known Limitations

---

- HTTPS requests pose a problem, as returning an HTTP response results in errors.
- The page renders oddly on mobile devices.

## 📝 License

---

MIT License - see [LICENSE.md](LICENSE.md)