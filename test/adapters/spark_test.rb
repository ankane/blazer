require_relative "../test_helper"

# bin/beeline -u jdbc:hive2://localhost:10000 -e 'CREATE DATABASE blazer_test;'

class SparkTest < ActionDispatch::IntegrationTest
  include AdapterTest

  def data_source
    "spark"
  end

  def test_run
    assert_result [{"hello" => "world"}], "SELECT 'world' AS hello"
  end

  def test_url_credentials
    source = Blazer::DataSource.new("spark", {"adapter" => "spark", "url" => "sasl://reader%40team:p%40ss+%2525@localhost/default"})
    stub_method(Hexspace::Client, :new, ->(**options) { options }) do
      options = Blazer::Adapters::SparkAdapter.new(source).send(:client)
      assert_equal "reader@team", options[:username]
      assert_equal "p@ss+%25", options[:password]
    end
  end

  def test_audit
    assert_audit "SELECT 'world' AS hello", "SELECT {var} AS hello", var: "world"
  end

  def test_string
    assert_result [{"hello" => "world"}], "SELECT {var} AS hello", var: "world"
  end

  def test_integer
    assert_result [{"hello" => "1"}], "SELECT {var} AS hello", var: "1"
  end

  def test_float
    assert_result [{"hello" => "1.5"}], "SELECT {var} AS hello", var: "1.5"
  end

  def test_time
    assert_result [{"hello" => "2022-01-01 08:00:00"}], "SELECT {created_at} AS hello", created_at: "2022-01-01 08:00:00"
  end

  def test_nil
    assert_result [{"hello" => nil}], "SELECT {var} AS hello", var: ""
  end

  def test_single_quote
    assert_result [{"hello" => "'"}], "SELECT {var} AS hello", var: "'"
  end

  def test_double_quote
    assert_result [{"hello" => '"'}], "SELECT {var} AS hello", var: '"'
  end

  def test_backslash
    assert_result [{"hello" => "\\"}], "SELECT {var} AS hello", var: "\\"
  end

  def test_no_rows
    result = ds.run_statement("SELECT 1 AS hello WHERE false")
    assert_equal ["hello"], result.columns
    assert_equal [], result.rows
  end

  def test_duplicate_columns
    result = ds.run_statement("SELECT 1 AS hello, 2 AS hello")
    assert_equal ["hello", "hello"], result.columns
    assert_equal [[1, 2]], result.rows
  end
end
