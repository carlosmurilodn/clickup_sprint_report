require "csv"

class SprintCsvExporter
  HEADERS = [
    "Task ID",
    "Task Name",
    "Description",
    "Status",
    "Priority",
    "Assignees",
    "Tags",
    "Due Date",
    "Start Date",
    "Time Estimate (hours)",
    "Time Spent (hours)",
    "Date Created",
    "Date Updated",
    "Date Closed",
    "Creator",
    "Custom Fields",
    "URL"
  ].freeze

  def initialize(tasks)
    @tasks = tasks
  end

  def generate
    CSV.generate(headers: true, col_sep: ";", encoding: "UTF-8") do |csv|
      csv << HEADERS
      @tasks.each do |task|
        csv << build_row(task)
      end
    end
  end

  private

  def build_row(task)
    [
      task["id"],
      task["name"],
      sanitize_description(task["description"]),
      task.dig("status", "status"),
      task.dig("priority", "priority"),
      format_assignees(task["assignees"]),
      format_tags(task["tags"]),
      format_timestamp(task["due_date"]),
      format_timestamp(task["start_date"]),
      format_time_estimate(task["time_estimate"]),
      format_time_spent(task["time_spent"]),
      format_timestamp(task["date_created"]),
      format_timestamp(task["date_updated"]),
      format_timestamp(task["date_closed"]),
      task.dig("creator", "username"),
      format_custom_fields(task["custom_fields"]),
      task["url"]
    ]
  end

  def format_assignees(assignees)
    return "" unless assignees
    assignees.map { |a| a["username"] }.compact.join(", ")
  end

  def sanitize_description(description)
    return "" unless description
    # Força encoding UTF-8 e remove quebras de linha
    description
      .encode("UTF-8", invalid: :replace, undef: :replace, replace: "")
      .gsub(/\r?\n/, " ")
      .strip
  end

  def format_tags(tags)
    return "" unless tags
    tags.map { |t| t["name"] }.compact.join(", ")
  end

  def format_timestamp(timestamp)
    return "" unless timestamp
    Time.at(timestamp.to_i / 1000).strftime("%d/%m/%Y %H:%M")
  end

  def format_time_estimate(ms)
    return "" unless ms
    (ms.to_f / 3_600_000).round(2)
  end

  def format_time_spent(ms)
    return "" unless ms
    (ms.to_f / 3_600_000).round(2)
  end

  def format_custom_fields(fields)
    return "" unless fields
    fields.filter_map { |f|
      value = extract_field_value(f)
      next if value.blank?
      "#{f['name']}: #{value}"
    }.join(" | ")
  end

  def extract_field_value(field)
    return field["value"] if field["value"].is_a?(String)
    return field["value"].to_s if field["value"].is_a?(Numeric)

    case field["type"]
    when "drop_down"
      field.dig("type_config", "options")&.find { |o| o["orderindex"] == field["value"] }&.dig("name")
    when "labels"
      selected = field["value"] || []
      options = field.dig("type_config", "options") || []
      options.select { |o| selected.include?(o["id"]) }.map { |o| o["label"] }.join(", ")
    when "date"
      format_timestamp(field["value"])
    when "users"
      (field["value"] || []).map { |u| u["username"] }.join(", ")
    else
      field["value"].to_s
    end
  end
end
