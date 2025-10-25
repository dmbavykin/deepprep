require "rails_helper"

RSpec.describe Openai::BuildQuestions, type: :service do
  subject(:service_call) { described_class.call(interview, practice_session) }

  let(:user) { create(:user, :confirmed) }
  let(:interview) do
    create(:interview,
           user:,
           role: "Senior Ruby Engineer",
           job_description: "Develop scalable Rails systems and APIs.")
  end
  let(:practice_session) { create(:practice_session, interview:) }

  before do
    allow(::FetchCompanyData).to receive(:call).and_return("Company builds AI products.")
  end

  describe ".call" do
    let(:expected_question) do
      "How would you design a scalable API in Rails to serve AI-generated content to millions of users, " +
        "discuss architecture components, database choices, and potential bottlenecks?"
    end

    it "returns parsed questions from OpenAI response" do
      VCR.use_cassette("build_questions_chat_gpt") do
        expect(::FetchCompanyData).to receive(:call).with(interview)
        result = service_call
        expect(result).to be_an(Array)
        expect(result.first["question"]).to eq(expected_question)
        practice_session.reload
        expect(practice_session.prompt_tokens).to eq(246)
        expect(practice_session.completion_tokens).to eq(2675)
      end
    end
  end

  describe "error handling" do
    context "when OpenAIClient raises an exception" do
      before do
        allow(::OpenAIClient.chat.completions).to receive(:create).and_raise(StandardError, "Boom")
      end

      it "logs the error and returns an empty array" do
        expect(Rails.logger).to receive(:error).with(/BuildQuestions error: Boom/)
        expect(service_call).to eq([])
      end
    end

    context "when response JSON is malformed" do
      before do
        malformed = instance_double(
          "OpenAI::Response",
          choices: [ instance_double("Choice", message: instance_double("Message", content: "not json")) ],
          usage: instance_double("Usage", prompt_tokens: 10, completion_tokens: 5)
        )
        allow(::OpenAIClient.chat.completions).to receive(:create).and_return(malformed)
      end

      it "rescues JSON parse error and returns []" do
        expect(Rails.logger).to receive(:error).with(/BuildQuestions error:/)
        result = service_call
        expect(result).to eq([])
      end
    end
  end
end
