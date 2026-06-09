require "json"
require "yaml"
require "date"

class Project
  attr_accessor :title, :team, :tags, :client, :start_date, :deadline, :budget, :status

  def initialize(title, team, tags, client, start_date, deadline, budget, status = "planned")
    @title = title
    @team = team
    @tags = tags
    @client = client
    @start_date = start_date
    @deadline = deadline
    @budget = budget
    @status = status
  end

  def to_h
    {
      title: title,
      team: team,
      tags: tags,
      client: client,
      start_date: start_date,
      deadline: deadline,
      budget: budget,
      status: status
    }
  end

  def self.from_h(hash)
    new(
      hash[:title] || hash["title"],
      hash[:team] || hash["team"],
      hash[:tags] || hash["tags"],
      hash[:client] || hash["client"],
      hash[:start_date] || hash["start_date"],
      hash[:deadline] || hash["deadline"],
      hash[:budget] || hash["budget"],
      hash[:status] || hash["status"] || "planned"
    )
  end
end

class ProjectManager
  attr_reader :collection

  def initialize
    @collection = {}
  end

  def add_project(project)
    collection[next_id] = project
  end

  def edit_project(id, new_data)
    project = collection[id]
    return nil unless project

    new_data.each do |key, value|
      project.public_send("#{key}=", value) if project.respond_to?("#{key}=")
    end

    project
  end

  def delete_project(id)
    collection.delete(id)
  end

  def list_projects
    collection.values
  end

  def find_by_title(query)
    query = query.to_s.downcase
    collection.select { |_id, project| project.title.to_s.downcase.include?(query) }
  end

  def filter_by_status(status)
    status = status.to_s.downcase
    collection.select { |_id, project| project.status.to_s.downcase == status }
  end

  def filter_by_tag(tag)
    tag = tag.to_s.downcase
    collection.select do |_id, project|
      project.tags.any? { |value| value.to_s.downcase == tag }
    end
  end

  def save_to_json(filename)
    payload = collection.transform_values(&:to_h)
    File.write(filename, JSON.pretty_generate(payload))
  end

  def load_from_json(filename)
    parsed = JSON.parse(File.read(filename), symbolize_names: true)
    @collection = parsed.each_with_object({}) do |(id, project_hash), memo|
      memo[id.to_i] = Project.from_h(project_hash)
    end
  rescue Errno::ENOENT
    @collection = {}
  end

  def save_to_yaml(filename)
    File.write(filename, YAML.dump(collection))
  end

  def load_from_yaml(filename)
    parsed = YAML.load_file(filename)
    @collection = parsed.each_with_object({}) do |(id, project), memo|
      memo[id.to_i] = project
    end
  rescue Errno::ENOENT
    @collection = {}
  end

  private

  def next_id
    (collection.keys.max || 0) + 1
  end
end

class App
  def initialize(manager = ProjectManager.new)
    @manager = manager
    load_data
  end

  def run
    loop do
      puts
      puts "1. List projects"
      puts "2. Add project"
      puts "3. Find by title"
      puts "4. Filter by status"
      puts "5. Filter by tag"
      puts "6. Save and exit"
      print "> "

      case gets&.chomp
      when "1"
        @manager.list_projects.each { |project| puts project.title }
      when "2"
        @manager.add_project(prompt_project)
      when "3"
        print "Title query: "
        p @manager.find_by_title(gets&.chomp || "")
      when "4"
        print "Status: "
        p @manager.filter_by_status(gets&.chomp || "")
      when "5"
        print "Tag: "
        p @manager.filter_by_tag(gets&.chomp || "")
      when "6"
        break
      else
        puts "Unknown command"
      end
    end
  ensure
    save_data
  end

  private

  def prompt_project
    print "Title: "
    title = gets&.chomp || ""
    print "Team members (comma-separated): "
    team = (gets&.chomp || "").split(",").map(&:strip).reject(&:empty?)
    print "Tags (comma-separated): "
    tags = (gets&.chomp || "").split(",").map(&:strip).reject(&:empty?)
    print "Client: "
    client = gets&.chomp || ""
    print "Start date (YYYY-MM-DD): "
    start_date = gets&.chomp || ""
    print "Deadline (YYYY-MM-DD): "
    deadline = gets&.chomp || ""
    print "Budget: "
    budget = gets&.chomp.to_f
    print "Status (planned/in_progress/completed/cancelled): "
    status = gets&.chomp || "planned"
    Project.new(title, team, tags, client, start_date, deadline, budget, status)
  end

  def load_data
    @manager.load_from_yaml("projects.yml")
    return unless @manager.collection.empty?

    @manager.load_from_json("projects.json")
  end

  def save_data
    @manager.save_to_yaml("projects.yml")
  end
end

if __FILE__ == $PROGRAM_NAME
  App.new.run
end