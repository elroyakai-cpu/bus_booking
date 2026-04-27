#!/usr/bin/env python
"""Simple script to install dependencies"""
import subprocess
import sys

packages = [
    "Flask==3.1.0",
    "Flask-MySQLdb==2.0.0",
    "Flask-WTF==1.2.2",
    "Werkzeug==3.1.3",
    "WTForms==3.2.1",
    "python-dotenv==1.1.0",
    "email-validator==2.2.0",
    "qrcode==8.1",
    "gunicorn==23.0.0",
    "pytest==8.3.5",
    "pytest-flask==1.3.0",
]

for package in packages:
    print(f"\n{'='*60}")
    print(f"Installing: {package}")
    print('='*60)
    result = subprocess.run(
        [sys.executable, "-m", "pip", "install", package],
        capture_output=False
    )
    if result.returncode != 0:
        print(f"Failed to install {package}")
        sys.exit(1)

print("\n" + "="*60)
print("All packages installed successfully!")
print("="*60)
