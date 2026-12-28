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

  def test_audit
    assert_audit "SELECT 'world' AS hello", "SELECT {var} AS hello", var: "world"
  end

  def test_sparse_column_chart
    run_statement "SELECT * FROM VALUES ('A', 'X', 1), ('B', 'Y', 2), ('B', 'X', 3) AS t(label, series, amount) ORDER BY label, series", format: "html"
    assert_includes response.body, '"name":"X","data":[["A",1],["B",3]]'
    assert_includes response.body, '"name":"Y","data":[["A",0],["B",2]]'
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
    assert_columns ["hello"], "SELECT 1 AS hello WHERE false"
  end

  def test_duplicate_columns
    assert_columns ["hello", "hello"], "SELECT 1 AS hello, 2 AS hello"
  end
end
