# frozen_string_literal: true

require "spec_helper"
require "rake"

RSpec.describe Trysac::RailsRoutesApiDocs::Railtie do
  let(:config) { Trysac::RailsRoutesApiDocs::Config.new }
  let(:folder) { Dir.mktmpdir }

  before do
    Rake.application = Rake::Application.new
    ShopApp.load_tasks
    config.output_dir = folder
    allow(Trysac::RailsRoutesApiDocs).to receive(:config).and_return(config)
  end

  after { FileUtils.remove_entry(folder) }

  def run_task
    Rake::Task["api_docs:generate"].tap(&:reenable).invoke
  end

  def files
    Dir.children(folder).sort.to_h { |name| [name, File.binread(File.join(folder, name))] }
  end

  it "writes openapi.json and API.md with rake api_docs:generate, with the same bytes in two runs" do
    first, second = Array.new(2) do
      expect { run_task }.to output(/^wrote .*API\.md$/).to_stdout.and output.to_stderr
      files
    end

    expect(first.keys).to eq(["API.md", "openapi.json"])
    expect(first).to eq(second)
  end

  it "shows every undocumented action, such as undocumented: users#show, and goes on" do
    expect { run_task }.to output("undocumented: users#show\nundocumented: pages#about\nundocumented: missing#index\n")
      .to_stderr.and output.to_stdout
  end

  it "ends with code 1 and writes nothing with strict: true" do
    config.strict = true

    expect { run_task }.to raise_error(SystemExit) { |error| expect(error.status).to eq(1) }
      .and output(/^undocumented: users#show$/).to_stderr
    expect(files).to be_empty
  end
end
