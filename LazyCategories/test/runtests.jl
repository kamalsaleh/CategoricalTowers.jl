using Test, Documenter, LazyCategories

@testset "Dependency exports" begin
    for dep in (LazyCategories.CAP, LazyCategories.CartesianCategories, LazyCategories.MonoidalCategories, LazyCategories.AdditiveClosuresForCAP, LazyCategories.ToolsForCategoricalTowers, LazyCategories.Toposes)
        for name in names(dep; all=true, imported=true)
            if Base.isexported(dep, name) && name ∉ LazyCategories.ExcludedNames &&
               (!isdefined(dep, name) || !(getfield(dep, name) isa Module))
                @test Base.isexported(LazyCategories, name)
            end
        end
    end
end

# doctest only the (comma-separated) docs/src files named in DOCTEST_FILES,
# or all .md files in docs/src if unset, so CI can split doctests across several jobs
# To test a subset locally, run: DOCTEST_FILES=file_1.md,file_2.md make test
docs_src = joinpath(pkgdir(LazyCategories), "docs", "src")
files_env = get(ENV, "DOCTEST_FILES", "")
files = isempty(files_env) ? sort(filter(f -> endswith(f, ".md"), readdir(docs_src))) : split(files_env, ',')

@info "Doctesting" files

mktempdir() do dir
    for f in files
        cp(joinpath(docs_src, f), joinpath(dir, f))
    end
    # test upto whitespaces
    doctest(dir, [LazyCategories]; doctestfilters=[r"\s+" => ""])
end
