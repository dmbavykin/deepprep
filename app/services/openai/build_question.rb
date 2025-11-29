module Openai
  class BuildQuestion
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
        messages: build_messages
      )

      track_tokens_usage(response)
      json = JSON.parse(response.choices.first.message.content)

      json["question"]
    rescue => e
      Rails.logger.error("Openai::BuildQuestion error: #{e.message}")
      nil
    end

    private

    attr_reader :interview, :practice_session

    def track_tokens_usage(response)
      practice_session.update(
        prompt_tokens: response.usage.prompt_tokens, # input tokens
        completion_tokens: response.usage.completion_tokens # output tokens
      )
    end

    def build_messages
      messages = [
        { role: "system", content: system_prompt },
        { role: "user", content: base_user_prompt }
      ]

      if practice_session.interview_questions.any?
        messages << {
          role: "assistant",
          content: "Here are the previously generated questions:\n\n#{previous_questions_json}"
        }

        messages << { role: "user", content: next_question_prompt }
      else
        messages << { role: "user", content: first_question_prompt }
      end

      messages
    end

    def system_prompt
      <<~PROMPT
        You are an expert technical interviewer AI.

        ALWAYS follow these rules:

        - Return ONLY valid JSON.
        - JSON must have exactly ONE top-level key: "question".
        - "question" must be an object with the keys:
          - "category"   (technical, behavioral, or company_fit)
          - "question"   (full question text)
          - "difficulty" (easy, medium, hard)
          - "topic"      (main theme, e.g. "System Design")
          - "rationale"  (why the question matters)

        Do NOT wrap output in Markdown code blocks.
        Do NOT include commentary or explanation outside JSON.
      PROMPT
    end

    def base_user_prompt
      <<~PROMPT
        Company Context:
        #{company_context}

        Role:
        #{interview.role}

        Job Description:
        #{interview.job_description}
      PROMPT
    end

    def first_question_prompt
      <<~PROMPT
        Generate EXACTLY 1 interview question.
        Return JSON in this form ONLY:

        {
          "question": {
            "category": "...",
            "question": "...",
            "difficulty": "...",
            "topic": "...",
            "rationale": "..."
          }
        }
      PROMPT
    end

    def next_question_prompt
      <<~PROMPT
        Using the previously generated questions above,
        generate EXACTLY 1 NEW and UNIQUE interview question.

        It MUST NOT duplicate or modify any older question.

        Return ONLY this JSON structure:

        {
          "question": {
            "category": "...",
            "question": "...",
            "difficulty": "...",
            "topic": "...",
            "rationale": "..."
          }
        }
      PROMPT
    end

    def previous_questions_json
      JSON.pretty_generate(
        practice_session.interview_questions.map do |q|
          {
            category:  q.category,
            question:  q.question,
            difficulty: q.difficulty,
            topic:     q.topic,
            rationale: q.rationale
          }
        end
      )
    end

    # ---- CONTEXT ----
    def company_context
      ::FetchCompanyData.call(interview)
    rescue => e
      Rails.logger.error("FetchCompanyData error: #{e.message}")
      "Company context unavailable. Use only the role and job description."
    end
  end
end
