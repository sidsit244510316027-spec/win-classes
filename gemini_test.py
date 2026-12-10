"""
Win Classes - Google Gemini AI Assistant Script
This script tests and demonstrates using the Google GenAI SDK.
"""

import os
import sys

# Try importing google-genai
try:
    from google import genai
except ImportError:
    print("----------------------------------------------------------------")
    print("Google GenAI SDK is not installed yet.")
    print("Please run:")
    print("    pip install -U google-genai")
    print("----------------------------------------------------------------")
    sys.exit(1)

# Retrieve or set API key
API_KEY = os.environ.get("GEMINI_API_KEY", "AQ.Ab8RN6KD-v-fxGKcjYjdjU-bHoPOEVpyJT9KUamFGPr30ug84w")

def ask_gemini(prompt: str):
    print(f"\n[Prompt]: {prompt}\n")
    client = genai.Client(api_key=API_KEY)
    
    # gemini-2.5-flash is Google's recommended fast, free-tier model
    response = client.models.generate_content(
        model="gemini-2.5-flash",
        contents=prompt,
    )
    print("[Gemini Response]:")
    print(response.text)

if __name__ == "__main__":
    test_prompt = "Explain how AI works in a few words for a Class 9 student"
    if len(sys.argv) > 1:
        test_prompt = " ".join(sys.argv[1:])
    ask_gemini(test_prompt)
