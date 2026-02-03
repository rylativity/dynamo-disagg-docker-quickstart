#/bin/bash

curl -i -X POST http://localhost:8000/v1/chat/completions \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "meta-llama/Llama-3.3-70B-Instruct",
      "messages": [
        { "role": "user", "content": "Tell me a story" }
      ],
      "stream": false,
      "max_tokens": 100
    }'
