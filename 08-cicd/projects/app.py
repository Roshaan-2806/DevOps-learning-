from flask import Flask

app = Flask(__name__)

@app.route("/")
def hello_world():
    return """
    <body style="background-color: lightgreen; text-align: center; font-family: Courier New;">
    <h1>Hello, Welcome to Roshaan's Webpage!</h1>
    </body>
    """
@app.route('/about')
def about():
    return """
    <body style="background-color: lightgreen; text-align: center; font-family: Courier New;">
    <p>My name is Roshaan and I am a graduate and working in tech</p>
      
    <p><a href= "https://www.linkedin.com/in/r-ashfaq"> My Linkedin</a></p>
    </body>
   """
