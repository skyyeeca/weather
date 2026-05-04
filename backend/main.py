# import os
# import requests
# from fastapi import FastAPI
# from dotenv import load_dotenv

# load_dotenv()

# # Ensure this matches the name in your .env file
# WEATHER_API_KEY = os.getenv("WEATHER_API_KEY") 

# app = FastAPI()

# def get_weather(city: str):
#     # Use the variable defined at the top of the file
#     url = f"https://api.openweathermap.org/data/2.5/weather?q={city}&appid={WEATHER_API_KEY}&units=metric"
    
#     response = requests.get(url)
    
#     if response.status_code != 200:
#         return {"error": "API failed", "details": response.text}

#     data = response.json()
#     return {
#         "city": data["name"],
#         "temperature": data["main"]["temp"],
#         "humidity": data["main"]["humidity"],
#         "description": data["weather"][0]["description"]
#     }

# @app.get("/weather")
# def weather_endpoint(city: str):
#     return get_weather(city)

import os
import requests
from fastapi import FastAPI, HTTPException
from dotenv import load_dotenv
from services.ai_service import get_weather_insight
from fastapi.middleware.cors import CORSMiddleware

load_dotenv()

WEATHER_API_KEY = os.getenv("WEATHER_API_KEY") 

app = FastAPI(title="Weather & AI Insight System")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Allows all origins, including your Flutter web port
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

def get_weather(city: str):
    url = f"https://api.openweathermap.org/data/2.5/weather?q={city}&appid={WEATHER_API_KEY}&units=metric"
    
    response = requests.get(url)
    
    if response.status_code != 200:
        return {"error": "API failed", "details": response.text}

    data = response.json()
    return {
        "city": data["name"],
        "temperature": data["main"]["temp"],
        "humidity": data["main"]["humidity"],
        "description": data["weather"][0]["description"]
    }

@app.get("/weather")
def weather_endpoint(city: str):
    result = get_weather(city)
    if "error" in result:
        raise HTTPException(status_code=400, detail=result)
    return result

@app.get("/ai-weather")
def ai_weather_endpoint(city: str):
    # 1. Fetch raw weather data
    weather_data = get_weather(city)
    
    if "error" in weather_data:
        raise HTTPException(status_code=400, detail=weather_data)

    # 2. Get AI recommendation based on that data
    insight = get_weather_insight(weather_data)

    return {
        "city": weather_data["city"],
        "weather": weather_data,
        "ai_recommendation": insight
    }