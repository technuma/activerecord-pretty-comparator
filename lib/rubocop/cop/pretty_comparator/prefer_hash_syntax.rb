# frozen_string_literal: true

module RuboCop
  module Cop
    module PrettyComparator
      # Detects `where` with SQL comparison placeholders that can be written
      # with activerecord-pretty-comparator's hash syntax.
      #
      # Only `>`, `>=`, `<`, and `<=` joined by `AND` are detected.
      #
      # @example
      #   # bad
      #   User.where("age >= ?", 18)
      #   User.where("created_at < ?", Time.current)
      #   User.where("id > ? AND id < ?", 10, 20)
      #
      #   # good
      #   User.where("age >=": 18)
      #   User.where("created_at <": Time.current)
      #   User.where("id >": 10, "id <": 20)
      class PreferHashSyntax < Base
        extend AutoCorrector

        MSG = "Use activerecord-pretty-comparator syntax instead of SQL placeholders."

        RESTRICT_ON_SEND = %i[where].freeze

        CONDITION = /\A(\w+(?:\.\w+)*)\s*(>=|<=|>|<)\s*\?\z/

        def on_send(node)
          sql, *values = node.arguments
          return unless convertible_arguments?(sql, values)
          return unless (keys = parse_keys(sql.str_content, values.size))

          add_offense(node) do |corrector|
            autocorrect(corrector, sql, values, keys)
          end
        end
        alias on_csend on_send

        private

        def convertible_arguments?(sql, values)
          sql&.str_type? && !values.empty? && values.none?(&:splat_type?)
        end

        def parse_keys(sql, values_count)
          matches = sql.strip.split(/\s+AND\s+/i).map { |part| CONDITION.match(part) }
          return unless matches.size == values_count && matches.all?

          matches.map { |match| "#{match[1]} #{match[2]}" }
        end

        def autocorrect(corrector, sql, values, keys)
          pairs = keys.zip(values).map { |key, value| "#{key.inspect}: #{value.source}" }
          corrector.replace(sql.source_range.join(values.last.source_range), pairs.join(", "))
        end
      end
    end
  end
end
