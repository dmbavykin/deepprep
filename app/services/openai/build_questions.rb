module Openai
  class BuildQuestions
    def self.call(interview, practice_session)
      new(interview, practice_session).call
    end

    def initialize(interview, practice_session)
      @interview = interview
      @practice_session = practice_session
    end

    def call
      response = ::OpenAIClient.chat.completions.create(
        model: Openai::DEFAULT_MODEL,
        response_format: { type: "json_object" },
        messages: messages
      )
      track_tokens_usage(response)
      json = JSON.parse(response.choices.first.message.content)
      json["questions"]
    rescue => e
      Rails.logger.error("Openai::BuildQuestions error: #{e.message}")
      []
    end

    private

    attr_reader :interview

    def track_tokens_usage(response)
      @practice_session.update(
        prompt_tokens: response.usage.prompt_tokens, # input tokens
        completion_tokens: response.usage.completion_tokens # outputs tokens
      )
    end

    def company_context
      ::FetchCompanyData.call(interview)
    rescue => e
      Rails.logger.error("FetchCompanyData error: #{e.message}")
      "We could not retrieve company information. Use only the role and job description."
    end

    def messages
      [
        { role: "system", content: system_prompt },
        { role: "user", content: user_prompt }
      ]
    end

    def system_prompt
      <<~PROMPT
        You are an expert technical interviewer AI.
        Your job is to generate clear, relevant, and insightful technical and behavioral interview questions
        based on company information, role, and job description.

        Output Format Rules:
        - Return ONLY valid JSON.
        - JSON structure must be an object with a single key "questions".
        - "questions" must be an array of exactly 10 objects.
        - Each object must have the following fields:
          - "category": one of ["technical", "behavioral", "company_fit"]
          - "question": the full question text
          - "difficulty": one of ["easy", "medium", "hard"]
          - "topic": the main focus area (e.g. "Ruby on Rails", "System Design", "Teamwork")
          - "rationale": short “why this question exists” or what it’s testing
        - Do NOT include any commentary or text outside the JSON.
      PROMPT
    end

    def user_prompt
      <<~PROMPT
        Company Context:
        #{company_context}

        Role: #{interview.role}

        Job Description:
        #{interview.job_description}

        Generate 10 questions that would be most relevant for preparing for an interview for this position.
        Mix technical, behavioral, and company-fit questions.
      PROMPT
    end
  end
end
