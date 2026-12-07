defmodule MixProject do
  use Mix.Project

  def project do
    [
      app: :advent_of_code_2026,
      version: "0.1.0",
      elixir: "~> 1.20",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      aliases: aliases()
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger]
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:credo, "~> 1.7", only: [:dev, :test], runtime: false}
      # {:dep_from_hexpm, "~> 0.3.0"},
      # {:dep_from_git, git: "https://github.com/elixir-lang/my_dep.git", tag: "0.1.0"}
    ]
  end

  def cli do
    [
      preferred_envs: [
        sanity_check: :test,
        verify: :test
      ]
    ]
  end

  defp aliases do
    [
      sanity_check: [
        "format --check-formatted",
        "compile --warnings-as-errors",
        "credo --strict"
      ],
      verify: [
        "format",
        "sanity_check",
        "test"
      ]
    ]
  end
end
