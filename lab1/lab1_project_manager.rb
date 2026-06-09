require "date"
require "json"
require "yaml"

module Lab1ProjectManager
  module_function

  def next_id(collection)
    (collection.keys.max || 0) + 1
  end

  def add_project(collection, title, team, tags, client, start_date, deadline, budget, status = "planned")
    id = next_id(collection)

    collection[id] = {
      title: title,
      team: team,
      tags: tags,
      client: client,
      start_date: start_date,
      deadline: deadline,
      budget: budget,
      status: status
    }

    collection
  end

  def edit_project(collection, id, new_data)
    project = collection[id]
    return nil unless project

    collection[id] = project.merge(new_data)
  end

  def delete_project(collection, id)
    collection.delete(id)
  end

  def list_projects(collection)
    collection.each do |id, project|
      puts "##{id}: #{project[:title]} (#{project[:status]})"
    end
  end

  def find_by_title(collection, query)
    query = query.to_s.downcase
    collection.select { |_id, project| project[:title].to_s.downcase.include?(query) }
  end

  def filter_by_status(collection, status)
    status = status.to_s.downcase
    collection.select { |_id, project| project[:status].to_s.downcase == status }
  end

  def filter_by_tag(collection, tag)
    tag = tag.to_s.downcase
    collection.select do |_id, project|
      project[:tags].any? { |value| value.to_s.downcase == tag }
    end
  end

  def save_to_json(collection, filename)
    File.write(filename, JSON.pretty_generate(collection))
  end

  def load_from_json(filename)
    data = JSON.parse(File.read(filename), symbolize_names: true)
    data.each_with_object({}) { |(id, project), memo| memo[id.to_i] = project }
  rescue Errno::ENOENT
    {}
  end

  def save_to_yaml(collection, filename)
    File.write(filename, YAML.dump(collection))
  end

  def load_from_yaml(filename)
    data = YAML.load_file(filename)
    data.each_with_object({}) { |(id, project), memo| memo[id.to_i] = project }
  rescue Errno::ENOENT
    {}
  end
end

if __FILE__ == $PROGRAM_NAME
  projects = {}

  Lab1ProjectManager.add_project(
    projects,
    "Website Redesign",
    ["Ivan Petrenko", "Maria Koval"],
    ["Web", "Ruby", "Rails"],
    "Romashka LLC",
    "2024-03-01",
    "2024-06-01",
    50_000.0,
    "in_progress"
  )

  Lab1ProjectManager.list_projects(projects)
end