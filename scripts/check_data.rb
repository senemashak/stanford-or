# Checks the files in _data for mistakes. Run from the repository's top folder:
#   ruby scripts/check_data.rb
require 'yaml'
require 'date'

ERRORS = []
ELSEWHERE_AREAS = YAML.safe_load(File.read('_config.yml', encoding: 'UTF-8'))['elsewhere_areas']

def load_data(name)
  text = File.read("_data/#{name}.yml", encoding: 'UTF-8')
  data = parse(text)
  ERRORS << "_data/#{name}.yml is empty" unless data
  data
rescue Psych::Exception => e
  ERRORS << "_data/#{name}.yml is not valid YAML: #{e.message}"
  nil
end

def parse(text)
  begin
    YAML.safe_load(text, permitted_classes: [Date])
  rescue ArgumentError
    YAML.safe_load(text, [Date])
  end
end

def check(where, list, required, allowed)
  return ERRORS << "#{where}: expected a list of entries" unless list.is_a?(Array)
  list.each_with_index do |entry, i|
    next ERRORS << "#{where}, entry #{i + 1}: expected fields such as 'name: ...'" unless entry.is_a?(Hash)
    label = "#{where}, entry #{i + 1} (#{entry['name'] || entry['speaker'] || entry['title'] || entry['label'] || '?'})"
    required.each { |k| ERRORS << "#{label}: '#{k}' is missing" if entry[k].to_s.strip.empty? }
    (entry.keys - allowed).each { |k| ERRORS << "#{label}: unknown field '#{k}'" }
    ERRORS << "#{label}: quarter must be Autumn, Winter, Spring or Summer" if entry.key?('quarter') && !%w[Autumn Winter Spring Summer].include?(entry['quarter'])
    ERRORS << "#{label}: area must be one of: #{ELSEWHERE_AREAS.join('; ')}" if entry.key?('area') && !ELSEWHERE_AREAS.include?(entry['area'])
    %w[url schedule].each do |k|
      ERRORS << "#{label}: #{k} must start with http:// or https://" if entry[k] && entry[k].to_s !~ %r{\Ahttps?://\S+\z}
    end
    ERRORS << "#{label}: email must look like name@example.edu" if entry['email'] && entry['email'].to_s !~ /\A[^\s@]+@[^\s@]+\.[^\s@]+\z/
    ERRORS << "#{label}: date must be a real date written YYYY-MM-DD" if entry.key?('date') && !entry['date'].is_a?(Date)
  end
  names = list.map { |e| e['name'] if e.is_a?(Hash) }.compact
  names.select { |n| names.count(n) > 1 }.uniq.each { |n| ERRORS << "#{where}: #{n} is listed twice" }
end

{ 'faculty' => %w[core affiliated emeritus], 'students' => %w[phd postdocs past_phd past_postdocs] }.each do |file, groups|
  data = load_data(file) or next
  next ERRORS << "_data/#{file}.yml: expected the groups #{groups.join(', ')}" unless data.is_a?(Hash)
  (data.keys - groups).each { |g| ERRORS << "_data/#{file}.yml: unknown group '#{g}'" }
  groups.each { |g| check("_data/#{file}.yml, #{g}", data[g] || [], %w[name], %w[name url areas note]) }
end
{
  'seminars' => [%w[date speaker title], %w[date time speaker affiliation title location url]],
  'centers' => [%w[name url area], %w[name url area about email top]],
  'events' => [%w[date name], %w[date name url about]],
  'courses' => [%w[quarter code title instructors], %w[quarter code title instructors url description]],
  'past_courses' => [%w[quarter code title instructors], %w[quarter code title instructors url description]],
  'news' => [%w[date title url], %w[date title url about top]],
  'related_seminars' => [%w[name area], %w[name area url schedule about not_home]],
  'history' => [%w[year text], %w[year text]]
}.each do |file, (required, allowed)|
  data = load_data(file)
  check("_data/#{file}.yml", data || [], required, allowed)
end

if ERRORS.empty?
  puts 'All data files look good.'
else
  puts ERRORS
  exit 1
end
