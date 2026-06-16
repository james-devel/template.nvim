local M = {}

M._plugin_data_path = vim.fn.stdpath('data') .. '/template.nvim'
M._templates_path = M._plugin_data_path .. '/templates'
M._default_opts = {
  'https://github.com/james-devel/cpp-template.git',
  'https://github.com/james-devel/python-template.git',
  'https://github.com/james-devel/flask-template.git',
}
M._opts = {}

--- Checks whether the options given to setup are valid.
--- @param opts table opts is expected to be an array of strings
--- @return boolean
function M._is_opts_valid(opts)
  if next(opts) == nil then
    return false
  end

  for _, value in ipairs(opts) do
    if not type(value) == 'string' then
      return false
    end
  end

  return true
end

--- Clones repo with git
--- @param repo string Url to a git repo
--- @param path string Path to where the repo should be cloned
--- @return nil
function M._git_clone(repo, path)
  local out = vim.fn.system({ 'git', 'clone', repo, path })
  if vim.v.shell_error ~= 0 then
    vim.notify('Failed to clone: ' .. repo .. '\n', vim.log.levels.ERROR)
    vim.notify('Error Message:\n' .. out, vim.log.levels.ERROR)
  end
end

--- Get project name from user
--- @return string Project name as a string
function M._get_project_name()
  local project_name = ''

  vim.ui.input({ prompt = 'Enter project name: ' }, function(input)
    if input then
        print('You typed: ' .. input)
        project_name = input
    end
  end)

  return project_name
end

--- Get template selection from user
--- @return string Git url as a string
function M._get_template_selection()
  local template_selection = ''

  vim.ui.select(M._opts, {
    prompt = 'Select template:',
    format_item = function(item)
        return item
    end,
  }, function(choice)
      if choice then
        template_selection = choice
      end
  end)

  return template_selection
end

--- Create a project
--- @return nil
function M._create_project()
  local project_name = M._get_project_name()
  local project_path = vim.uv.cwd() .. '/' .. project_name

  if vim.uv.fs_stat(project_path) then
    vim.notify('\n' .. project_path .. ' exists!', vim.log.levels.ERROR)
    return
  end

  local template = M._get_template_selection()

  vim.notify('\nCreating: ' .. project_path, vim.log.levels.INFO)
  M._git_clone(template, project_path)
end

--- Setup for template.nvim
--- @return nil
function M.setup(opts)
  if M._is_opts_valid(opts) then
    M._opts = opts
  else
    M._opts = M._default_opts
  end

  vim.api.nvim_create_user_command('CloneTemplate', function()
    M._create_project()
  end, {})
end

return M
