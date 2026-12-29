# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Luciq::CrashesCLI do
  describe 'list --type' do
    it 'accepts FORCE_RESTART and passes it on to the query' do
      query = instance_double(Luciq::Commands::Query)
      expect(Luciq::Commands::Query).to receive(:new)
        .with(hash_including('type' => %w[CRASH FORCE_RESTART])).and_return(query)
      expect(query).to receive(:crashes_list)

      expect { Luciq::CLI.start(%w[crashes list --slug my-app --mode production --type CRASH FORCE_RESTART]) }
        .not_to raise_error
    end

    it 'still rejects an unknown type before any request' do
      expect(Luciq::Commands::Query).not_to receive(:new)

      expect { Luciq::CLI.start(%w[crashes list --slug my-app --mode production --type BOGUS]) }
        .to raise_error(SystemExit).and output(/Expected all values of '--type' to be one of .*; got BOGUS/).to_stderr
    end
  end
end

RSpec.describe Luciq::ApmCLI do
  describe 'funnel-events --event-type' do
    it 'accepts user_event and passes it on to the query' do
      query = instance_double(Luciq::Commands::Query)
      expect(Luciq::Commands::Query).to receive(:new)
        .with(hash_including('event_type' => 'user_event')).and_return(query)
      expect(query).to receive(:apm_funnel_events)

      expect { Luciq::CLI.start(%w[apm funnel-events --slug a --mode production --event-type user_event]) }
        .not_to raise_error
    end

    it 'still rejects an unknown event type before any request' do
      expect(Luciq::Commands::Query).not_to receive(:new)

      expect { Luciq::CLI.start(%w[apm funnel-events --slug a --mode production --event-type bogus]) }
        .to raise_error(SystemExit).and output(/Expected '--event-type' to be one of .*; got bogus/).to_stderr
    end
  end
end

RSpec.describe Luciq::IssuesCLI do
  describe 'list --sort-by' do
    it 'accepts cost and passes it on to the query' do
      query = instance_double(Luciq::Commands::Query)
      expect(Luciq::Commands::Query).to receive(:new)
        .with(hash_including('sort_by' => 'cost')).and_return(query)
      expect(query).to receive(:issues_list)

      expect { Luciq::CLI.start(%w[issues list --slug a --mode production --sort-by cost]) }
        .not_to raise_error
    end

    it 'still rejects an unknown sort field before any request' do
      expect(Luciq::Commands::Query).not_to receive(:new)

      expect { Luciq::CLI.start(%w[issues list --slug a --mode production --sort-by loss]) }
        .to raise_error(SystemExit).and output(/Expected '--sort-by' to be one of .*; got loss/).to_stderr
    end
  end

  describe 'list --tab' do
    it 'accepts done and passes it on to the query' do
      query = instance_double(Luciq::Commands::Query)
      expect(Luciq::Commands::Query).to receive(:new)
        .with(hash_including('tab' => 'done')).and_return(query)
      expect(query).to receive(:issues_list)

      expect { Luciq::CLI.start(%w[issues list --slug a --mode production --tab done]) }
        .not_to raise_error
    end

    it 'rejects an unknown tab before any request' do
      expect(Luciq::Commands::Query).not_to receive(:new)

      expect { Luciq::CLI.start(%w[issues list --slug a --mode production --tab all]) }
        .to raise_error(SystemExit).and output(/Expected '--tab' to be one of .*; got all/).to_stderr
    end
  end
end

RSpec.describe Luciq::BugsCLI do
  describe 'update' do
    let(:client) { instance_double(Luciq::API::Client) }

    before do
      ENV['LUCIQ_AUTH_TOKEN'] = 'token-123'
      allow(Luciq::API::Client).to receive(:new).and_return(client)
    end

    # Thor would otherwise pass the option's own name, and post "comment" as the comment.
    %w[assignee team comment].each do |flag|
      it "reads a bare --#{flag} as blank and sends nothing" do
        expect(client).not_to receive(:invoke_tool)

        expect { Luciq::CLI.start(%W[bugs update --slug a --mode production --number 7 --#{flag} --status closed]) }
          .to output(/--#{flag} needs/).to_stdout.and raise_error(SystemExit)
      end
    end
  end
end
