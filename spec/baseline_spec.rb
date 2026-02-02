# NOTE: this spec tests things that are 'outside' of HM/nix-darwin
RSpec.describe "Baseline" do
  describe "full-disk encryption" do
    it "is enabled" do
      expect(command!("fdesetup status").stdout.chomp).to eq("FileVault is On.")
    end
  end

  context "Firewall" do
    it "is enabled" do
      if ShellLib.macos_version >= :sequoia
        expect(
          command!("/usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate")
        ).to be_success.and include("enabled")
      else
        expect(
          defaults("/Library/Preferences/com.apple.alf")["globalstate"]
        ).to eq(1)
      end
    end

    it "is running" do
      expect(program "socketfilterfw").to be_running
    end
  end

  context "Rosetta 2", :arm do
    it "is installed" do
      expect(program "oahd").to be_running
    end
  end

  context "Homebrew" do
    describe program("brew") do
      its("--version") { should include(/homebrew/i) }
    end
  end
end
