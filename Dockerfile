FROM python:3.15
ENV PYTHONUNBUFFERED=1

ENV WAIT_VERSION 2.12.1
ADD https://github.com/ufoscout/docker-compose-wait/releases/download/$WAIT_VERSION/wait /wait
RUN chmod +x /wait

WORKDIR /app
COPY requirements.txt /app/

RUN pip install -r requirements.txt
COPY . /app/

COPY infrastructure/docker/entrypoint.sh /
RUN chmod +x /entrypoint.sh
ENTRYPOINT ["/entrypoint.sh"]

EXPOSE 8000
