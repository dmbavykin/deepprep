# frozen_string_literal: true

require "rails_helper"

RSpec.describe ScoreAnswer, type: :service do
  let(:user) { create(:user, :confirmed) }
  let(:interview) { create(:interview, user:) }
  let(:practice_session) { create(:practice_session, :ready, interview:) }
  let(:question) { create(:interview_question, :answered, practice_session:) }
  let!(:answer) { create(:question_answer, interview_question: question) }

  subject(:service) { described_class.new(interview.id, question.id) }

  before do
    allow(Openai::ScoreAnswer).to receive(:call)
                                    .and_return({ score: 88, feedback: "Strong structure and clarity" })
  end

  context "when the question is answered" do
    it "calls Openai::ScoreAnswer with correct arguments" do
      expect(Openai::ScoreAnswer).to receive(:call).with(interview, practice_session, question)
      service.call
    end

    it "updates the answer with score and feedback and marks question as scored" do
      service.call

      answer.reload
      question.reload

      expect(answer.score).to eq(88)
      expect(answer.feedback).to eq("Strong structure and clarity")
      expect(question).to be_scored
    end

    context "when all questions become scored" do
      it "marks the practice_session as completed and sets total score" do
        service.call
        practice_session.reload

        expect(practice_session).to be_completed
        expect(practice_session.score).to eq(88)
      end
    end

    context "when multiple questions exist" do
      let!(:other_question) { create(:interview_question, :scored, practice_session:) }
      let!(:other_answer) { create(:question_answer, interview_question: other_question, score: 75) }

      it "marks practice_session as completed and updates score once all are scored" do
        service.call

        practice_session.reload
        expect(practice_session).to be_completed
        expect(practice_session.score).to eq(81)
      end
    end

    context "when multiple questions exist" do
      let!(:other_question) { create(:interview_question, :scoring, practice_session:) }
      let!(:other_answer) { create(:question_answer, interview_question: other_question) }

      it "does not mark practice_session as completed until all are scored" do
        service.call
        expect(practice_session.reload).to be_in_progress
        expect(practice_session.score).to be_nil
      end
    end
  end

  context "when question is not answered" do
    let(:question) { create(:interview_question, :scoring, practice_session:) }

    it "does not call Openai::ScoreAnswer" do
      service.call
      expect(Openai::ScoreAnswer).not_to have_received(:call)
    end

    it "does not modify the answer" do
      expect { service.call }.not_to change { answer.reload.score }
    end
  end
end
