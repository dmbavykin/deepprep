require "openai"

OpenAIClient = OpenAI::Client.new(
  api_key: Rails.application.credentials.open_ai_key || "sk-proj-key"
)
