FROM python:3.11-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app.py .

# Change false to true, commit and push to main to demo a bad deploy.
ARG SIMULATE_FAILURE=false
ENV SIMULATE_FAILURE=$SIMULATE_FAILURE

EXPOSE 8080

CMD ["python", "app.py"]
