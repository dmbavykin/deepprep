module Openai
  class ScoreAnswer
    def self.call(interview, practice_session, question)
      new(interview, practice_session, question).call
    end

    def initialize(interview, practice_session, question)
      @interview = interview
      @practice_session = practice_session
      @question = question
      @answer = question.question_answer
    end

    def call
      response = ::OpenAIClient.chat.completions.create(
        model: Openai::DEFAULT_MODEL,
        response_format: { type: "json_object" },
        messages: messages
      )

      track_tokens_usage(response)
      json = JSON.parse(response.choices.first.message.content)
      {
        score: json["score"].to_i.clamp(0, 100),
        feedback: json["feedback"]
      }
    rescue => e
      Rails.logger.error("Openai::ScoreAnswer error: #{e.message}")
      {}
    end

    private

    attr_reader :interview, :practice_session, :question, :answer

    def track_tokens_usage(response)
      practice_session.prompt_tokens += response.usage.prompt_tokens # input tokens
      practice_session.completion_tokens += response.usage.completion_tokens # outputs tokens
      practice_session.save
    end

    def company_context
      ::FetchCompanyData.call(interview)
    rescue => e
      Rails.logger.error("FetchCompanyData error: #{e.message}")
      "We could not retrieve company information. Use only the role and job description."
    end

    def sanitize_feedback(text)
      ActionController::Base.helpers.sanitize(text, tags: %w[p ul ol li b i em strong code pre br], attributes: %w[class])
    end

    def messages
      [
        { role: "system", content: system_prompt },
        { role: "user", content: user_prompt }
      ]
    end

    def system_prompt
      <<~PROMPT
        You are an expert AI interviewer and technical evaluator.
        Your task:
        - Evaluate a candidate's written answer to a specific interview question.
        - Use the company context, role, and job description to better understand what the question is testing.
        - Be objective, consistent, and fair.

        Output **MUST** be valid JSON, with exactly the following structure:
        {
          "score": integer (0–100),
          "feedback": {
            "strengths": [ "string", "string", ... ],
            "weaknesses": [ "string", "string", ... ],
            "suggestions": [ "string", "string", ... ]
          }
        }

        Formatting & rules:
        - Always include all three feedback keys even if one array is empty.
        - Each array item must be a single, clear sentence (avoid long paragraphs).
        - Do NOT include HTML or Markdown inside strings.
        - Do NOT include commentary, code, or reasoning outside of JSON.
        - Keep feedback practical, concise, and relevant to the question.
        - Do NOT repeat the score or summarize it inside feedback.
        - Do NOT add “next steps,” “follow-up questions,” or external links.
        - Use factual, constructive tone. Avoid generic praise (e.g., “Good job!”).
      PROMPT
    end


    def user_prompt
      <<~PROMPT
        Company Context:
        #{company_context}

        Role: #{interview.role}
        Job Description:
        #{interview.job_description}

        Interview Question:
        "#{question.question}"

        Candidate's Answer:
        "#{answer.content}"

        Now, evaluate this answer and respond with the required JSON structure.
      PROMPT
    end
  end
end
