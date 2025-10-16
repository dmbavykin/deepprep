module Openai
  class CompanyResearch
    def initialize(transcript)
      @transcript = transcript
    end

    def call
      result = OpenAIClient.chat.completions.create(
        model: "gpt-5-nano",
        messages:,
        temperature: 0.2,
      # TODO: Enable it for extended logging on OpenAI dashboard
      # store: true,
      # metadata: {
      #   "action" => "sentiment"
      # },
        )
      Rails.logger.info result
      result
    end

    private

    def messages
      [
        { role: "system", content: system_prompt },
        { role: "user", content: user_prompt }
      ]
    end

    def system_prompt
      <<~PROMPT
        You are an AI assistant specialized in analyzing ...
      PROMPT
    end

    def user_prompt
      <<~PROMPT
        
        #{@transcript}
      PROMPT
    end
  end
end
