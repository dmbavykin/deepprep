RSpec.describe FetchCompanyData, type: :service do
  let(:interview) { create(:interview, company_url:) }
  let(:company_url) { "https://careers.distribusion.com/o/senior-ruby-software-engineer-all-genders" }

  describe ".call" do
    context "when using real website", :vcr do
      it "returns meaningful content from the company page" do
        VCR.use_cassette("fetch_distribution_sse_job_description") do
          result = described_class.call(interview)
          expect(result).to be_a(String)
          expect(result).to include("Ruby")
          expect(result.length).to be_between(100, 6000)
        end
      end
    end
  end
end
