function CodeBlock(block)
  if block.classes[1] == 'mermaid' then
    -- Use system temp directory for cross-platform safety
    local tmpdir = os.getenv 'TMPDIR' or os.getenv 'TEMP' or '/tmp'

    -- Hash the text to generate a unique filename
    local hash = pandoc.sha1(block.text)
    local mmd_file = tmpdir .. '/' .. hash .. '.mmd'
    local img_file = tmpdir .. '/' .. hash .. '.png'

    -- Write the Mermaid syntax to the temp .mmd file
    local f = io.open(mmd_file, 'w')
    if f then
      f:write(block.text)
      f:close()
    else
      return nil -- Fallback to text if file creation fails
    end

    -- Run Mermaid CLI (transparent background)
    local cmd = string.format('mmdc -i "%s" -o "%s" -b transparent', mmd_file, img_file)
    os.execute(cmd)

    -- Clean up the .mmd text file.
    -- Note: We intentionally leave the .png file so WeasyPrint can read it during PDF generation.
    os.remove(mmd_file)

    -- Replace the original code block with the generated image
    return pandoc.Para { pandoc.Image({ pandoc.Str 'Mermaid Diagram' }, img_file) }
  end
end
