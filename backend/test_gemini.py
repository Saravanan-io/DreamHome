from google import genai
import os
from dotenv import load_dotenv

load_dotenv()

api_key = os.getenv("GEMINI_API_KEY")

if api_key:
    client = genai.Client(api_key=api_key)
    try:
        response = client.models.generate_content(
            model='gemini-2.0-flash',
            contents="Hello, verify API key."
        )
        print("Success: Model initialized")
        print(f"Response received: {response.text[:20]}...")
    except Exception as e:
        print(f"Error: {e}")
else:
    print("API Key not found in .env")
