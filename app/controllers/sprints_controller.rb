class SprintsController < ApplicationController
  before_action :set_client

  # GET /projects/:project_id/sprints - Lista as sprints (lists) de um projeto (folder)
  def index
    @folder_id = params[:project_id]
    lists = @client.lists(@folder_id)

    # Ordena da mais recente para a mais antiga (por data de criação)
    @sprints = lists.sort_by { |l| l["date_created"].to_i }.reverse.map do |list|
      {
        id: list["id"],
        name: list["name"],
        task_count: list["task_count"],
        status: list.dig("status", "status"),
        start_date: format_date(list["start_date"]),
        due_date: format_date(list["due_date"])
      }
    end

    @project_name = lists.first&.dig("folder", "name") || "Projeto"
  rescue ClickupApiError => e
    flash.now[:alert] = e.message
    @sprints = []
    @project_name = "Projeto"
  end

  # GET /projects/:project_id/sprints/:id/export - Exporta CSV da sprint
  def export
    @folder_id = params[:project_id]
    list_id = params[:id]

    tasks = @client.tasks(list_id)
    csv_data = SprintCsvExporter.new(tasks).generate

    # Adiciona BOM para Excel reconhecer UTF-8
    bom = "\xEF\xBB\xBF"
    csv_with_bom = bom + csv_data

    # Busca o nome da list para o nome do arquivo
    lists = @client.lists(@folder_id)
    sprint = lists.find { |l| l["id"] == list_id }
    filename = "sprint_#{sprint&.dig('name')&.parameterize || list_id}_#{Date.today}.csv"

    send_data csv_with_bom,
              filename: filename,
              type: "text/csv; charset=utf-8",
              disposition: "attachment"
  rescue ClickupApiError => e
    redirect_to project_sprints_path(@folder_id), alert: e.message
  end

  private

  def set_client
    @client = ClickupClient.new
  end

  def format_date(timestamp)
    return "—" unless timestamp
    Time.at(timestamp.to_i / 1000).strftime("%d/%m/%Y")
  end
end
