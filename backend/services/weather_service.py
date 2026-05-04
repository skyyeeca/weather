import requests
import os

API_KEY = os.getenv("WEATHER_API_KEY")

def get_weather(city: str):
    url = f"http://api.weatherapi.com/v1/current.json?key={API_KEY}&q={city}"

    response = requests.get(url)

    if response.status_code != 200:
        return {
            "error": "API failed",
            "details": response.text
        }

    data = response.json()

    return {
        "city": data["location"]["name"],
        "temperature": data["current"]["temp_c"],
        "humidity": data["current"]["humidity"],
        "description": data["current"]["condition"]["text"]
    }