import requests

url = "http://localhost:11434/api/generate"

data = {
    "model": "qwen2.5:1.5b",
    "prompt": "Explain weekly revenue analysis in two sentences.",
    "stream": False
}

response = requests.post(
    url,
    json=data,
    timeout=180
)

response.raise_for_status()

print(response.json()["response"])