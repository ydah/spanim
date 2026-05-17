# spanim

`spanim` is an experimental 2D animation tool that compiles a Ruby animation script with Spinel and draws through a small C shim. The current implementation focuses on the headless backend first so it can be tested without a GUI.

## Current Status

Implemented:

- CLI entrypoint: `help`, `--version`, `doctor`, `build`, `run`, `test`, `new`
- Spinel-compatible runtime: `Spanim::Scene`, `App`, `Canvas`, `Color`, `Anim`, `Ease`
- C ABI and headless backend
- raylib backend source
- source bundling and headless build/link path
- unit tests and headless integration tests

## Requirements

- Ruby
- C compiler available as `cc` or `CC`
- Spinel executable for `build`
- raylib and `pkg-config` for `--backend raylib`

## Usage

```sh
ruby bin/spanim --version
ruby bin/spanim help
ruby bin/spanim doctor --backend headless
```

Build the sample with the headless backend:

```sh
ruby bin/spanim build examples/bouncing_ball.rb --backend headless --spinel ../spinel/spinel -o build/bouncing_ball_headless
SP2D_HEADLESS_FRAMES=3 ./build/bouncing_ball_headless
```

Generate C only:

```sh
ruby bin/spanim build examples/bouncing_ball.rb --backend headless --spinel ../spinel/spinel --c-only --trace-cmd
```

Run tests:

```sh
ruby bin/spanim test --backend headless --spinel ../spinel/spinel
```

## Ruby Runtime Constraints

Files under `runtime/` are bundled into the user script and compiled by Spinel. They intentionally avoid `require`, `eval`, `send`, `define_method`, `class_eval`, and `module_eval`.

The CLI under `lib/spanim_cli/` runs on CRuby and may use the Ruby standard library.

## Example

```ruby
class BouncingBall < Spanim::Scene
  def initialize
    @x = 80.0
    @y = 225.0
    @vx = 180.0
    @radius = 28.0
    @bg = Spanim::Color.rgb(18, 18, 24)
    @ball = Spanim::Color.rgb(255, 120, 80)
    @white = Spanim::Color.rgb(240, 240, 245)
  end

  def update(t, dt)
    @x = @x + @vx * dt
  end

  def draw(c)
    c.clear(@bg)
    c.text("Spinel 2D Animation", 24.0, 24.0, 24, @white)
    c.circle(@x, @y, @radius, @ball)
  end
end

Spanim.run(BouncingBall.new, 800, 450, "bouncing ball", 60)
```
