# frozen_string_literal: true

RSpec.describe ScoreAnswer, type: :service do
  let(:user) { create(:user, :confirmed) }
  let(:interview) { create(:interview, user:) }
  let(:practice_session) { create(:practice_session, interview:) }
  let(:question) { create(:interview_question, :answered, practice_session:) }
  let!(:answer) { create(:question_answer, interview_question: question) }

  subject(:service) { described_class.new(interview.id, question.id) }

  before do
    allow(Openai::ScoreAnswer).to receive(:call).and_return({ score: 88, feedback: "Strong structure and clarity" })
  end

  context "when question is answered" do
    it "calls Openai::ScoreAnswer with correct arguments" do
      expect(Openai::ScoreAnswer).to receive(:call).with(interview, practice_session, question)

      service.call
    end

    it "updates the answer with score and feedback" do
      service.call

      answer.reload
      expect(answer.score).to eq(88)
      expect(answer.feedback).to eq("Strong structure and clarity")
      expect(question.reload).to be_scored
    end
  end

  context "when question is not answered" do
    let(:question) { create(:interview_question, :scoring, practice_session:) }

    it "does not call Openai::ScoreAnswer" do
      service.call
      expect(Openai::ScoreAnswer).not_to have_received(:call)
    end

    it "does not modify the answer" do
      expect {
        service.call
      }.not_to change { answer.reload.score }
    end
  end
end

