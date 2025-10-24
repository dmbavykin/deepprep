require "rails_helper"

RSpec.describe BuildQuestions, type: :service do
  subject(:service) { described_class.new(interview.id, practice_session.id) }

  let(:user) { create(:user, :confirmed) }
  let(:interview) { create(:interview, user:) }
  let(:practice_session) { create(:practice_session, interview:) }

  let(:raw_questions) do
    [
      {
        category: "Behavioral",
        difficulty: "Easy",
        topic: "Teamwork",
        question: "Tell me about a time you worked in a team.",
        rationale: "Tests collaboration skills"
      },
      {
        category: "Technical",
        difficulty: "Medium",
        topic: "Ruby",
        question: "Explain the difference between a block, a proc, and a lambda.",
        rationale: "Tests deep Ruby knowledge"
      }
    ]
  end

  before do
    allow(Openai::BuildQuestions).to receive(:call)
                                       .with(interview, practice_session)
                                       .and_return(raw_questions)
  end

  describe "#call" do
    context "when there are no existing interview questions" do
      it "calls Openai::BuildQuestions with correct arguments" do
        expect(Openai::BuildQuestions).to receive(:call).with(interview, practice_session)
        service.call
      end

      it "creates new InterviewQuestion records for the session" do
        expect {
          service.call
        }.to change { practice_session.interview_questions.count }.by(2)

        question = practice_session.interview_questions.first
        expect(question.category).to eq("Behavioral")
        expect(question.topic).to eq("Teamwork")
      end

      it "marks the practice_session as ready" do
        service.call
        expect(practice_session.reload).to be_ready
      end
    end

    context "when interview questions already exist" do
      before { create(:interview_question, practice_session: practice_session) }

      it "does not call Openai::BuildQuestions" do
        service.call
        expect(Openai::BuildQuestions).not_to have_received(:call)
      end

      it "does not create additional questions" do
        expect {
          service.call
        }.not_to change { practice_session.interview_questions.count }
      end
    end
  end
end
