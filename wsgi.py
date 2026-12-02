from app import create_app

app = create_app()

if __name__ == "__main__":
    # Lancement local uniquement (en production, c'est gunicorn) :
    # écoute sur la machine seule, sans le debugger Werkzeug
    app.run(host="127.0.0.1", port=8000)
