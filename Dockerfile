
FROM python:3.12-slim

WORKDIR /app

RUN pip install --no-cache-dir streamlit

COPY app.py .
COPY conversions.py .

EXPOSE 8501

CMD ["streamlit", "run", "app.py", "--server.headless=true", "--server.address=0.0.0.0"]
