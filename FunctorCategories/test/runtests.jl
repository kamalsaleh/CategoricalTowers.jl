# set warn_overwrite to 0
opts = Base.JLOptions()
opts_dict = Dict(key=>getfield(opts, key) for key ∈ fieldnames(Base.JLOptions))
opts_dict[:warn_overwrite] = 0
new_opts = Base.JLOptions(getindex.(Ref(opts_dict), Symbol.(fieldnames(Base.JLOptions)))...)
unsafe_store!(Base.cglobal(:jl_options, Base.JLOptions), new_opts)

using Test, Documenter, FunctorCategories

@testset "Dependency exports" begin
    for dep in (FunctorCategories.MatricesForHomalg, FunctorCategories.CAP, FunctorCategories.MonoidalCategories, FunctorCategories.CartesianCategories, FunctorCategories.QuotientCategories, FunctorCategories.LinearAlgebraForCAP, FunctorCategories.LinearClosuresForCAP, FunctorCategories.AdditiveClosuresForCAP, FunctorCategories.FreydCategoriesForCAP, FunctorCategories.ToolsForCategoricalTowers, FunctorCategories.Toposes, FunctorCategories.FinSetsForCAP, FunctorCategories.FpCategories, FunctorCategories.FpLinearCategories, FunctorCategories.LocalesForCAP, FunctorCategories.FiniteCocompletions, FunctorCategories.PresheafCategories, FunctorCategories.SubcategoriesForCAP, FunctorCategories.SliceCategories, FunctorCategories.GeneralizedMorphismsForCAP)
        for name in names(dep; all=true, imported=true)
            if Base.isexported(dep, name) && name ∉ FunctorCategories.ExcludedNames &&
               (!isdefined(dep, name) || !(getfield(dep, name) isa Module))
                @test Base.isexported(FunctorCategories, name)
            end
        end
    end
end

# doctest only the (comma-separated) docs/src files named in DOCTEST_FILES,
# or all .md files in docs/src if unset, so CI can split doctests across several jobs
# To test a subset locally, run: DOCTEST_FILES=file_1.md,file_2.md make test
docs_src = joinpath(pkgdir(FunctorCategories), "docs", "src")
files_env = get(ENV, "DOCTEST_FILES", "")
files = isempty(files_env) ? sort(filter(f -> endswith(f, ".md"), readdir(docs_src))) : split(files_env, ',')

@info "Doctesting" files

mktempdir() do dir
    for f in files
        cp(joinpath(docs_src, f), joinpath(dir, f))
    end
    # test upto whitespaces
    doctest(dir, [FunctorCategories]; doctestfilters=[r"\s+" => ""])
end
