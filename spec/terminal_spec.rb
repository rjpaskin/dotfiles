RSpec.describe "Terminal" do
  describe shell_variable("TERMINFO_DIRS") do
    let(:ghostty_terminfo) { directory("/Applications/Ghostty.app/Contents/Resources/terminfo") }

    before do
      expect(ghostty_terminfo).to exist.and(be_a_directory)
    end

    its(:search_path) { should include(ghostty_terminfo) }
  end

  describe home_path("Library/Application Support/com.mitchellh.ghostty/config") do
    it { should be_absent }
  end
end
