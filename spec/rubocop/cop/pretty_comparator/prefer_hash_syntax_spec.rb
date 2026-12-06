# frozen_string_literal: true

require "rubocop/cop/pretty_comparator"
require "rubocop/rspec/support"

RSpec.describe RuboCop::Cop::PrettyComparator::PreferHashSyntax, :config do
  include RuboCop::RSpec::ExpectOffense

  describe "SQL placeholder detection and correction" do
    it "detects and corrects greater than" do
      expect_offense(<<~RUBY)
        User.where("age > ?", 18)
        ^^^^^^^^^^^^^^^^^^^^^^^^^ Use activerecord-pretty-comparator syntax instead of SQL placeholders.
      RUBY

      expect_correction(<<~RUBY)
        User.where("age >": 18)
      RUBY
    end

    it "detects and corrects greater than or equal" do
      expect_offense(<<~RUBY)
        User.where("age >= ?", 18)
        ^^^^^^^^^^^^^^^^^^^^^^^^^^ Use activerecord-pretty-comparator syntax instead of SQL placeholders.
      RUBY

      expect_correction(<<~RUBY)
        User.where("age >=": 18)
      RUBY
    end

    it "detects and corrects less than" do
      expect_offense(<<~RUBY)
        Post.where("created_at < ?", Time.current)
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use activerecord-pretty-comparator syntax instead of SQL placeholders.
      RUBY

      expect_correction(<<~RUBY)
        Post.where("created_at <": Time.current)
      RUBY
    end

    it "detects and corrects less than or equal" do
      expect_offense(<<~RUBY)
        Post.where("views <= ?", 1000)
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use activerecord-pretty-comparator syntax instead of SQL placeholders.
      RUBY

      expect_correction(<<~RUBY)
        Post.where("views <=": 1000)
      RUBY
    end

    it "detects and corrects table.column syntax" do
      expect_offense(<<~RUBY)
        User.joins(:posts).where("posts.created_at > ?", 1.month.ago)
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use activerecord-pretty-comparator syntax instead of SQL placeholders.
      RUBY

      expect_correction(<<~RUBY)
        User.joins(:posts).where("posts.created_at >": 1.month.ago)
      RUBY
    end

    it "detects and corrects multiple comparisons with AND" do
      expect_offense(<<~RUBY)
        User.where("age >= ? AND age <= ?", 18, 65)
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use activerecord-pretty-comparator syntax instead of SQL placeholders.
      RUBY

      expect_correction(<<~RUBY)
        User.where("age >=": 18, "age <=": 65)
      RUBY
    end

    it "detects and corrects different columns with AND" do
      expect_offense(<<~RUBY)
        Post.where("user_id > ? AND created_at < ?", 100, Time.current)
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use activerecord-pretty-comparator syntax instead of SQL placeholders.
      RUBY

      expect_correction(<<~RUBY)
        Post.where("user_id >": 100, "created_at <": Time.current)
      RUBY
    end

    it "detects and corrects lowercase and" do
      expect_offense(<<~RUBY)
        User.where("age > ? and created_at <= ?", 18, Time.current)
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use activerecord-pretty-comparator syntax instead of SQL placeholders.
      RUBY

      expect_correction(<<~RUBY)
        User.where("age >": 18, "created_at <=": Time.current)
      RUBY
    end

    it "detects and corrects extra whitespace in SQL" do
      expect_offense(<<~RUBY)
        User.where("  age   >   ?  ", 18)
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use activerecord-pretty-comparator syntax instead of SQL placeholders.
      RUBY

      expect_correction(<<~RUBY)
        User.where("age >": 18)
      RUBY
    end

    it "preserves the receiver chain" do
      expect_offense(<<~RUBY)
        User.active.where("age > ?", 18)
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use activerecord-pretty-comparator syntax instead of SQL placeholders.
      RUBY

      expect_correction(<<~RUBY)
        User.active.where("age >": 18)
      RUBY
    end

    it "preserves complex expressions as values" do
      expect_offense(<<~RUBY)
        User.where("created_at >= ?", user.registration_date)
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use activerecord-pretty-comparator syntax instead of SQL placeholders.
      RUBY

      expect_correction(<<~RUBY)
        User.where("created_at >=": user.registration_date)
      RUBY
    end

    it "detects and corrects without an explicit receiver" do
      expect_offense(<<~RUBY)
        where("age > ?", 18)
        ^^^^^^^^^^^^^^^^^^^^ Use activerecord-pretty-comparator syntax instead of SQL placeholders.
      RUBY

      expect_correction(<<~RUBY)
        where("age >": 18)
      RUBY
    end

    it "detects and corrects without parentheses" do
      expect_offense(<<~RUBY)
        where "age > ?", 18
        ^^^^^^^^^^^^^^^^^^^ Use activerecord-pretty-comparator syntax instead of SQL placeholders.
      RUBY

      expect_correction(<<~RUBY)
        where "age >": 18
      RUBY
    end

    it "detects and corrects safe navigation" do
      expect_offense(<<~RUBY)
        relation&.where("age > ?", 18)
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use activerecord-pretty-comparator syntax instead of SQL placeholders.
      RUBY

      expect_correction(<<~RUBY)
        relation&.where("age >": 18)
      RUBY
    end
  end

  describe "cases that should not be detected" do
    it "ignores hash-style conditions" do
      expect_no_offenses(<<~RUBY)
        User.where(age: 18)
      RUBY
    end

    it "ignores LIKE conditions" do
      expect_no_offenses(<<~RUBY)
        User.where("name LIKE ?", "%john%")
      RUBY
    end

    it "ignores IN conditions" do
      expect_no_offenses(<<~RUBY)
        User.where("status IN (?)", ["active", "pending"])
      RUBY
    end

    it "ignores OR conditions" do
      expect_no_offenses(<<~RUBY)
        User.where("age > ? OR name = ?", 18, "admin")
      RUBY
    end

    it "ignores AND conditions mixed with other operators" do
      expect_no_offenses(<<~RUBY)
        User.where("age > ? AND name = ?", 18, "admin")
      RUBY
    end

    it "ignores functions" do
      expect_no_offenses(<<~RUBY)
        User.where("DATE(created_at) > ?", Date.current)
      RUBY
    end

    it "ignores other ActiveRecord methods" do
      expect_no_offenses(<<~RUBY)
        User.having("age > ?", 18)
      RUBY
    end

    it "ignores where with a single argument" do
      expect_no_offenses(<<~RUBY)
        User.where("active = true")
      RUBY
    end

    it "ignores where with no arguments" do
      expect_no_offenses(<<~RUBY)
        User.where
      RUBY
    end

    it "ignores when placeholders don't match values" do
      expect_no_offenses(<<~RUBY)
        User.where("age > ? AND age < ?", 18)
      RUBY
    end

    it "ignores splat values" do
      expect_no_offenses(<<~RUBY)
        User.where("age > ?", *values)
      RUBY
    end

    it "ignores named placeholders" do
      expect_no_offenses(<<~RUBY)
        User.where("age > :age", age: 18)
      RUBY
    end
  end
end
