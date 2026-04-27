"""
seed_users.py - Seed default users into the database

Usage:
    python seed_users.py
"""

from werkzeug.security import generate_password_hash
from app import create_app, mysql

def seed_users():
    """Add default users to the database."""
    app = create_app("development")
    
    with app.app_context():
        conn = mysql.get_db()
        cursor = conn.cursor()
        
        # Default password for both users
        default_password = "Pass@2026!"
        password_hash = generate_password_hash(default_password)
        
        users = [
            {
                "full_name": "Admin User",
                "email": "admin",
                "password_hash": password_hash,
                "role": "admin",
                "phone": "+1-234-567-8901",
            },
            {
                "full_name": "Basic User",
                "email": "basic",
                "password_hash": password_hash,
                "role": "passenger",
                "phone": "+1-234-567-8902",
            },
        ]
        
        try:
            for user in users:
                # Check if user already exists
                cursor.execute(
                    "SELECT user_id FROM users WHERE email = %s",
                    (user["email"],)
                )
                if cursor.fetchone():
                    print(f"✓ User '{user['email']}' already exists. Skipping...")
                    continue
                
                # Insert new user
                cursor.execute(
                    """
                    INSERT INTO users 
                    (full_name, email, password_hash, role, phone, is_active)
                    VALUES (%s, %s, %s, %s, %s, 1)
                    """,
                    (
                        user["full_name"],
                        user["email"],
                        user["password_hash"],
                        user["role"],
                        user["phone"],
                    )
                )
                conn.commit()
                print(f"✓ Created user: {user['email']} ({user['full_name']})")
            
            print("\n✓ Database seeding completed successfully!")
            print(f"  Default password for both users: {default_password}")
            
        except Exception as e:
            conn.rollback()
            print(f"✗ Error seeding database: {e}")
        finally:
            cursor.close()

if __name__ == "__main__":
    seed_users()
