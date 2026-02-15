local tests = {
  "tests.test_render",
  "tests.test_query",
  "tests.test_timers",
  "tests.test_raw",
  "tests.test_dom_methods",
  "tests.test_svg",
  "tests.test_node_types",
  "tests.test_document",
  "tests.test_doctype",
}

local failed = 0
for _, name in ipairs(tests) do
  local ok, runner = pcall(require, name)
  if not ok then
    io.stderr:write("Failed to load " .. name .. ": " .. tostring(runner) .. "\n")
    failed = failed + 1
  else
    local ok_run, err = pcall(runner)
    if not ok_run then
      io.stderr:write("Test failed: " .. name .. "\n" .. tostring(err) .. "\n")
      failed = failed + 1
    else
      print("Passed: " .. name)
    end
  end
end

if failed > 0 then
  os.exit(1)
end

print("All tests passed")
