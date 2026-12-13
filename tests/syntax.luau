-- Vérifie que tous les fichiers Luau compilent.  Usage : lune run tests/syntax.luau
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local failures = 0
local function walk(dir)
	for _, name in fs.readDir(dir) do
		local path = dir .. "/" .. name
		if fs.isDir(path) then
			walk(path)
		elseif string.match(name, "%.luau$") then
			local ok, err = pcall(luau.compile, fs.readFile(path))
			if not ok then
				failures += 1
				print("ERREUR", path, err)
			end
		end
	end
end
walk("src")
print(if failures == 0 then "Syntaxe OK" else failures .. " fichier(s) en erreur")
if failures > 0 then
	error("syntax")
end
