FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app.py CHANGELOG.md ./
COPY static ./static
RUN useradd -r -u 1001 panel && mkdir -p /data && chown panel /data
USER panel
ENV PANEL_DB=/data/panel.db
EXPOSE 8000
CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "8000", "--proxy-headers", "--forwarded-allow-ips", "*", "--no-server-header"]
