# 1. Base image: small Python 3.12
FROM python:3.12-slim

# 2. Folder inside the container
WORKDIR /app

# 3. Dependencies first (cached layer)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# 4. Then the code
COPY app.py .

# 5. Non-root user
RUN useradd --create-home appuser
USER appuser

# 6. App port
EXPOSE 5000

# 7. Health check
HEALTHCHECK --interval=10s --timeout=3s --retries=3 \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:5000/health', timeout=2)"

# 8. Start command
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "app:create_app()"]