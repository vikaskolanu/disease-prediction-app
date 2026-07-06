FROM python:3.12-slim

ADD api /app
WORKDIR /app

# Main dependencies
RUN apt -y update
RUN apt -y install cmake git g++ gcc python3-dev

# Libs
RUN pip install -r requirements.txt

EXPOSE 8000

ENTRYPOINT ["uvicorn", "app:app", "--host", "0.0.0.0", "--reload"]
