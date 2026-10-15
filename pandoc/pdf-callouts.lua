function BlockQuote(el)
  if #el.content == 0 then
    return nil
  end

  -- Check if the first block inside the quote is a paragraph
  local first_block = el.content[1]
  if first_block.t ~= 'Para' and first_block.t ~= 'Plain' then
    return nil
  end
  if #first_block.content < 1 then
    return nil
  end

  -- Check if the paragraph starts with a string matching [!type]
  local first_inline = first_block.content[1]
  if first_inline.t ~= 'Str' then
    return nil
  end

  local callout_match = first_inline.text:match '^%[%!([%w_-]+)%]'
  if not callout_match then
    return nil
  end

  local callout_type = callout_match:lower()
  local title = ''

  -- Find where the title ends (at the first linebreak)
  local title_end_idx = 1
  for i, inline in ipairs(first_block.content) do
    if inline.t == 'LineBreak' or inline.t == 'SoftBreak' then
      title_end_idx = i
      break
    end
    -- Gather the rest of the first line as the title
    if i > 1 then
      if inline.t == 'Str' then
        title = title .. inline.text
      elseif inline.t == 'Space' then
        title = title .. ' '
      end
    end
  end

  -- Clean up title or use default (e.g., "Note")
  title = title:match '^%s*(.-)%s*$' -- trim whitespace
  if title == '' then
    title = callout_type:gsub('^%l', string.upper)
  end

  -- Remove the title elements from the body text
  local new_content = {}
  for i = title_end_idx + 1, #first_block.content do
    table.insert(new_content, first_block.content[i])
  end
  first_block.content = new_content

  -- If the first paragraph is now empty (it was just a title), remove it
  if #first_block.content == 0 then
    table.remove(el.content, 1)
  end

  -- Construct HTML Divs for WeasyPrint to style
  local title_div = pandoc.Div({ pandoc.Plain { pandoc.Str(title) } }, { class = 'callout-title' })
  local content_div = pandoc.Div(el.content, { class = 'callout-content' })

  return pandoc.Div({ title_div, content_div }, {
    class = 'callout',
    ['data-callout'] = callout_type,
  })
end
