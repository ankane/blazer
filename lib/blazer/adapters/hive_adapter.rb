module Blazer
  module Adapters
    class HiveAdapter < BaseAdapter
      def run_statement(statement, comment)
        columns = []
        rows = []
        error = nil

        begin
          sql = "#{statement} /*#{comment}*/"
          if defined?(Hexspace::Result)
            result = client.execute(sql, result_object: true)
            columns = result.columns
            rows = result.rows
          else
            result = client.execute(sql)
            columns = result.any? ? result.first.keys : []
            rows = result.map(&:values)
          end
        rescue => e
          error = e.message
        end

        [columns, rows, error]
      end

      def tables
        client.execute("SHOW TABLES").map { |r| r["tab_name"] }
      end

      def preview_statement
        "SELECT * FROM {table} LIMIT 10"
      end

      # https://cwiki.apache.org/confluence/display/Hive/LanguageManual+Types#LanguageManualTypes-StringsstringStrings
      def quoting
        :backslash_escape
      end

      # has variable substitution, but sets for session
      # https://cwiki.apache.org/confluence/display/Hive/LanguageManual+VariableSubstitution
      def parameter_binding
      end

      protected

      def client
        @client ||= begin
          uri = URI.parse(settings["url"])
          Hexspace::Client.new(
            host: uri.host,
            port: uri.port,
            username: uri.user && URI::DEFAULT_PARSER.unescape(uri.user),
            password: uri.password && URI::DEFAULT_PARSER.unescape(uri.password),
            database: uri.path.delete_prefix("/"),
            mode: uri.scheme.to_sym
          )
        end
      end
    end
  end
end
