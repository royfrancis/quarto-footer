-- Project shortcodes used by the footer in _quarto.yml
return {
  ['year'] = function()
    return os.date("%Y")
  end,
  ['greet'] = function(args)
    return "hello " .. pandoc.utils.stringify(args[1])
  end
}
