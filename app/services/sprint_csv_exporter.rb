require "csv"

class SprintCsvExporter
  BASE_HEADERS = [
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
    "URL"
  ].freeze

  def initialize(tasks)
    @tasks = tasks
    @custom_field_names = extract_all_custom_field_names
  end

  def generate
    headers = BASE_HEADERS + @custom_field_names

    CSV.generate(headers: true, col_sep: ";", encoding: "UTF-8") do |csv|
      csv << headers
      @tasks.each do |task|
        csv << build_row(task)
      end
    end
  end

  private

  # Coleta todos os nomes de custom fields únicos presentes nas tasks
  def extract_all_custom_field_names
    @tasks
      .flat_map { |task| task["custom_fields"] || [] }
      .map { |f| f["name"] }
      .uniq
  end

  def build_row(task)
    base = [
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
      task["url"]
    ]

    # Adiciona uma coluna para cada custom field
    custom_fields = task["custom_fields"] || []
    custom_values = @custom_field_names.map do |field_name|
      field = custom_fields.find { |f| f["name"] == field_name }
      field ? extract_field_value(field) : ""
    end

    base + custom_values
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
