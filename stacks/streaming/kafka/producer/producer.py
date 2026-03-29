import json
import os
import random
import time
from datetime import datetime

from confluent_kafka import Producer
from faker import Faker

fake = Faker()

KAFKA_BROKER = os.getenv("KAFKA_BROKER", "ds-kafka:9092")
TOPIC = os.getenv("KAFKA_TOPIC", "clickstream-events")
EVENTS_PER_SECOND = int(os.getenv("EVENTS_PER_SECOND", "5"))

ACTIONS = ["page_view", "click", "add_to_cart", "remove_from_cart", "purchase", "search"]
PAGES = [
    "/", "/products", "/products/electronics", "/products/accessories",
    "/cart", "/checkout", "/search", "/account", "/orders",
    "/products/1", "/products/2", "/products/7", "/products/10", "/products/15",
]
DEVICES = ["desktop", "mobile", "tablet"]
COUNTRIES = ["KR", "US", "JP", "CN", "DE", "FR", "ES", "GB"]
REFERRERS = ["google", "direct", "facebook", "instagram", "email", "naver", "none"]

# Persistent user pool for realistic sessions
USER_POOL = [fake.uuid4()[:8] for _ in range(50)]
SESSION_POOL = {}


def get_session(user_id: str) -> str:
    if user_id not in SESSION_POOL or random.random() < 0.05:
        SESSION_POOL[user_id] = fake.uuid4()[:12]
    return SESSION_POOL[user_id]


def generate_event() -> dict:
    user_id = random.choice(USER_POOL)
    return {
        "user_id": user_id,
        "session_id": get_session(user_id),
        "page_url": random.choice(PAGES),
        "action": random.choice(ACTIONS),
        "timestamp": int(datetime.now().timestamp() * 1000),
        "device_type": random.choice(DEVICES),
        "country": random.choice(COUNTRIES),
        "referrer": random.choice(REFERRERS),
    }


def delivery_report(err, msg):
    if err:
        print(f"Delivery failed: {err}")


def main():
    producer = Producer({"bootstrap.servers": KAFKA_BROKER, "client.id": "clickstream-producer"})
    print(f"Producer started: broker={KAFKA_BROKER}, topic={TOPIC}, rate={EVENTS_PER_SECOND}/sec")

    count = 0
    interval = 1.0 / EVENTS_PER_SECOND

    try:
        while True:
            event = generate_event()
            producer.produce(
                topic=TOPIC,
                key=event["user_id"],
                value=json.dumps(event),
                callback=delivery_report,
            )
            producer.poll(0)
            count += 1

            if count % 100 == 0:
                print(f"Produced {count} events (latest: {event['action']} by {event['user_id']})")

            time.sleep(interval)
    except KeyboardInterrupt:
        print(f"Shutting down. Total events: {count}")
    finally:
        producer.flush()


if __name__ == "__main__":
    main()
