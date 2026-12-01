import time

import redis
from flask import Flask

app = Flask(__name__)
cache = redis.Redis(host="redis", port=6379)


def get_hit_count():
    retries = 5
    while True:
        try:
            return cache.incr("hits")
        except redis.ConnectionError:
            if retries == 0:
                raise
            retries -= 1
            time.sleep(0.5)


@app.route("/")
def hello():
    count = get_hit_count()
    # return f"Hello Krish! I have been seen {count} times.\n"
    return f"Hello Docker! I have been seen {count} times.\n"


# docker build -t docker-compose-tests .
# docker run --rm -p 5000:5000 docker-compose-tests
# docker compose stop
