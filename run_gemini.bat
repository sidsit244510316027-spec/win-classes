@echo off
REM ============================================================
REM Setup and run Gemini AI Python script on Windows
REM ============================================================

set GEMINI_API_KEY=AQ.Ab8RN6KD-v-fxGKcjYjdjU-bHoPOEVpyJT9KUamFGPr30ug84w

echo [1/2] Installing/Upgrading google-genai...
pip install -U google-genai

echo.
echo [2/2] Running Gemini AI test...
python gemini_test.py "Explain how photosynthesis works in 2 sentences"

pause
