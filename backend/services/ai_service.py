import os
from dotenv import load_dotenv
from groq import Groq

load_dotenv()

# Initialize the Groq client
api_key = os.getenv("GROQ_API_KEY")
if not api_key:
    raise ValueError("GROQ_API_KEY is missing in your .env file.")

client = Groq(api_key=api_key)

def get_weather_insight(weather_data: dict):
    """
    Uses Groq (Llama 3) to generate a fast weather recommendation.
    """
    prompt = (
        f"You are a helpful weather assistant.\n\n"
        f"City: {weather_data['city']}\n"
        f"Temp: {weather_data['temperature']}°C\n"
        f"Humidity: {weather_data['humidity']}%\n"
        f"Condition: {weather_data['description']}\n\n"
        f"Give a very short, helpful recommendation for a normal person in 1-2 sentences."
    )

    try:
        # Llama-3.3-70b is excellent for reasoning and very fast on Groq
        chat_completion = client.chat.completions.create(
            messages=[
                {
                    "role": "user",
                    "content": prompt,
                }
            ],
            model="llama-3.3-70b-versatile",
        )
        
        return chat_completion.choices[0].message.content
        
    except Exception as e:
        if "429" in str(e):
            return "The AI is currently cooling down. Please try again in a few seconds."
        return f"Groq AI Error: {str(e)}"