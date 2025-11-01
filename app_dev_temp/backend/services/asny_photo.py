from google.genai import types
from google import genai
from dotenv import load_dotenv
import os

load_dotenv()
api_key = os.getenv('API_KEY')

class AIPhotoAnalyzer:
    @staticmethod
    def analyze_image(image_bytes: bytes):
        client = genai.Client(api_key=api_key)
        #     # print(image_bytes)
        #     #print(type(image_bytes))
        
        response = client.models.generate_content(
            model='gemini-2.5-flash',
            config=types.GenerateContentConfig(
                system_instruction="you need to help me Analyze the kcal of food wrapped in pictures，then just output the kacl number",),
            contents=[
                types.Part.from_bytes(
                # data=file,
                data=image_bytes,
                mime_type='image/jpeg',
                ),
                'Caption this image.'
            ]
        )    
        return response
