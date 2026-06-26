class ProjectsController < ApplicationController
  before_action :set_client

  # GET / - Lista todos os spaces e suas folders (projetos)
  def index
    @spaces = @client.spaces
    @projects = @spaces.flat_map do |space|
      @client.folders(space["id"]).map do |folder|
        {
          id: folder["id"],
          name: folder["name"],
          space_name: space["name"],
          task_count: folder["task_count"]
        }
      end
    end
  rescue ClickupApiError => e
    flash.now[:alert] = e.message
    @projects = []
  end

  private

  def set_client
    @client = ClickupClient.new
  end
end
