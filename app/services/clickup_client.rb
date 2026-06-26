class ClickupClient
  include HTTParty
  base_uri "https://api.clickup.com/api/v2"

  def initialize
    @token = ENV.fetch("CLICKUP_API_TOKEN")
    @team_id = ENV.fetch("CLICKUP_TEAM_ID")
    @options = {
      headers: {
        "Authorization" => @token,
        "Content-Type" => "application/json"
      }
    }
  end

  # Retorna todos os Spaces do Workspace
  def spaces
    response = self.class.get("/team/#{@team_id}/space", @options)
    handle_response(response)["spaces"]
  end

  # Retorna todas as Folders (projetos) de um Space
  def folders(space_id)
    response = self.class.get("/space/#{space_id}/folder", @options)
    handle_response(response)["folders"]
  end

  # Retorna todas as Lists (sprints) de uma Folder
  def lists(folder_id)
    response = self.class.get("/folder/#{folder_id}/list", @options)
    handle_response(response)["lists"]
  end

  # Retorna todas as tasks de uma List com paginação
  def tasks(list_id, page: 0)
    all_tasks = []
    loop do
      response = self.class.get(
        "/list/#{list_id}/task",
        @options.merge(query: { page: page, subtasks: true, include_closed: true })
      )
      data = handle_response(response)
      tasks_page = data["tasks"]
      all_tasks.concat(tasks_page)
      break if tasks_page.size < 100
      page += 1
    end
    all_tasks
  end

  # Retorna uma task específica com todos os custom fields
  def task(task_id)
    response = self.class.get("/task/#{task_id}", @options.merge(query: { custom_task_ids: false, include_subtasks: true }))
    handle_response(response)
  end

  private

  def handle_response(response)
    unless response.success?
      raise ClickupApiError.new(
        "ClickUp API Error: #{response.code} - #{response.body}"
      )
    end
    response.parsed_response
  end
end

class ClickupApiError < StandardError; end
