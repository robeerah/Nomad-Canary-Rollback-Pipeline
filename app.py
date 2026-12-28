from flask import Flask, jsonify
import os

app = Flask(__name__)

@app.route('/health')
def health():
    
    if os.environ.get('SIMULATE_FAILURE', 'false').lower() == 'true':
        return jsonify({"status": "error", "message": "The food truck is on fire!"}), 500
    
    return jsonify({"status": "healthy", "message": "Classic Burger is good!"}), 200

@app.route('/')
def home():
    return jsonify({"message": "Welcome to the Demo Food Truck!"})

if __name__ == '__main__':
   
    app.run(host='0.0.0.0', port=8080)