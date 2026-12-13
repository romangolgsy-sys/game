import random
import string
import json

def generate_key():
    # Генерируем ключ формата XXXX-XXXX-XXXX
    parts = []
    for _ in range(3):
        part = ''.join(random.choices(string.ascii_uppercase + string.digits, k=4))
        parts.append(part)
    return "-".join(parts)

def create_keys(amount, filename="keys.json"):
    keys = [generate_key() for _ in range(amount)]
    with open(filename, "w") as f:
        json.dump(keys, f, indent=4)
    print(f"Сгенерировано {amount} ключей в {filename}")

if __name__ == "__main__":
    create_keys(100) # Сгенерировать 100 ключей
