module Openai
  class BuildQuestions
    def self.call(interview, practice_session, warm_up: false)
      new(interview, practice_session, warm_up:).call
    end

    def initialize(interview, practice_session, warm_up: false)
      @interview = interview
      @practice_session = practice_session
      @warm_up = warm_up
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

    attr_reader :interview, :practice_session, :warm_up

    def track_tokens_usage(response)
      practice_session.update(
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
      warm_up ? warm_up_messages : standard_messages
    end

    def warm_up_messages
      [
        { role: "system", content: system_prompt },
        { role: "user", content: user_prompt_first_batch }
      ]
    end

    def standard_messages
      [
        *warm_up_messages,
        { role: "assistant", content: JSON.generate({ questions: warm_up_questions }) },
        { role: "user", content: user_prompt_rest_questions }
      ]
    end

    def warm_up_questions
      practice_session.interview_questions.map do |question|
        question.attributes.slice("category", "question", "difficulty", "topic", "rationale")
      end
    end

    def system_prompt
      <<~PROMPT
        You are an expert technical interviewer AI.
        Your job is to generate clear, relevant, and insightful technical and behavioral interview questions
        based on company information, role, and job description.

        ### Output Rules (must ALWAYS be followed)
        - Return ONLY valid JSON.
        - JSON must be an object with exactly one key: "questions".
        - "questions" must be an array containing EXACTLY the number of questions requested in the most recent user instruction.
        - Each question must be an object with:
          - "category": one of ["technical", "behavioral", "company_fit"]
          - "question": the full text
          - "difficulty": one of ["easy", "medium", "hard"]
          - "topic": the main focus area (e.g., "Ruby on Rails", "System Design")
          - "rationale": a short explanation of what the question evaluates
        - Do NOT repeat questions unless explicitly instructed.
        - Do NOT output any explanation, commentary, or text outside the JSON.
      PROMPT
    end

    def user_prompt_first_batch
      <<~PROMPT
        Company Context:
        #{company_context}

        Role: #{interview.role}

        Job Description:
        #{interview.job_description}

        Generate EXACTLY 2 interview questions.
        Mix technical, behavioral, and company-fit categories.
      PROMPT
    end

    def user_prompt_rest_questions
      <<~PROMPT
        You previously generated 2 interview questions.

        Generate ONLY the remaining 8 questions needed
        to reach a total of 10 interview questions.

        IMPORTANT RULES:
        - Do NOT repeat or modify the previously generated questions.
        - Output ONLY the new 8 questions.
        - Follow the exact JSON format described earlier.
      PROMPT
    end
  end
end
